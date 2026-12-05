"""
News Curation AI Agent
----------------------
Fetches Indian news from RSS feeds (The Hindu, NDTV, Times of India, Indian
Express, Mint, Economic Times, Business Standard, Hindustan Times, The Wire,
Scroll.in) and Hacker News, uses Groq to analyse each article into three
structured sections (Overview, Why it matters, Impact), and persists results
to Supabase.

Two execution modes (selected via --mode flag):

  --mode articles (default every 3h via article_pipeline.yml)
      Stages 1-3: Fetch → Process → Save
      API: NVIDIA_API_KEY

  --mode features (runs once at 6 AM IST via daily_features.yml)
      Stages 4-6: Headlines → The Divide
      API: NVIDIA_API_KEY  (separate workflow keeps the schedule isolated)

  --mode all  (local dev / manual run)
      All 6 stages in sequence.

Splitting into two workflows prevents the daily editorial features
from competing with the every-3h article processing for the same
API rate-limit quota at the same time.
"""

import argparse
import json
import logging
import sys
import time
from pathlib import Path
from typing import Any

import yaml
from dotenv import load_dotenv

# Print immediately so the terminal doesn't look stuck during heavy imports
print("Initializing NewsBack Pipeline... (Loading AI libraries, please wait 3-5s)")

from config import (
    CATEGORIES,
    BATCH_SIZE,
    INTER_ARTICLE_SLEEP,
    MAX_ARTICLES_PER_CATEGORY,
    MIN_TECH_ARTICLES_PER_FETCH,
    MAX_TECH_ARTICLES_PER_FETCH,
    MAX_ARTICLES_PER_SOURCE_FOR_TECH,
    get_max_articles_for_category,
    get_min_articles_for_category,
    get_max_articles_per_source_for_category,
    MAX_TOTAL_ARTICLES_PER_RUN,
    SOURCE_TIER_1,
    MAHARASHTRA_TABLE_NAME,
    MIN_MAHARASHTRA_ARTICLES_PER_FETCH,
    MAX_MAHARASHTRA_ARTICLES_PER_FETCH,
)
from fetchers import NewsAPIFetcher, RSSFetcher, MaharashtraRSSFetcher
from fetchers import WebScraperFetcher
from processor import analyze_article, analyze_maharashtra_article, initialize_llm
from database import (
    get_supabase_client,
    get_maharashtra_supabase_client,
    save_article,
    save_articles_batch,
    save_maharashtra_articles_batch,
)
from deduplication import DedupCache, FUZZY_THRESHOLD
from ranker import rank_articles
from thefuzz import fuzz
from wrangler import wrangle_articles, wrangle_maharashtra_articles
from headlines_extractor import extract_and_save_headlines, extract_and_save_maharashtra_headlines


# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
load_dotenv()

# ---------------------------------------------------------------------------
# Logging configuration
# ---------------------------------------------------------------------------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  [%(levelname)s]  %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
    force=True,
    handlers=[
        logging.StreamHandler(sys.stdout),
    ],
)
logger = logging.getLogger(__name__)


# ---------------------------------------------------------------------------
# Stage 1 — Fetch
# ---------------------------------------------------------------------------

def _load_sources() -> tuple[list[str], list[str]]:
    """
    Load RSS feed URLs and web landing pages from ``sources.yaml``.

    Falls back to the hardcoded lists below if the file is missing,
    so the pipeline still works without the YAML file.

    Returns
    -------
    tuple[list[str], list[str]]
        ``(rss_feed_urls, landing_pages)``
    """
    sources_path = Path(__file__).parent / "sources.yaml"
    if sources_path.exists():
        try:
            with sources_path.open("r", encoding="utf-8") as fh:
                data = yaml.safe_load(fh) or {}
            rss   = data.get("rss_feeds",    []) or []
            pages = data.get("landing_pages", []) or []
            if rss or pages:
                logger.info(
                    "[Config] Loaded %d RSS feeds and %d landing pages from sources.yaml",
                    len(rss),
                    len(pages),
                )
                return rss, pages
        except Exception as exc:
            logger.warning(
                "[Config] Could not read sources.yaml — using built-in defaults. Error: %s", exc
            )

    # ── Hardcoded fallback (mirrors sources.yaml defaults) ────────────────
    rss_feed_urls: list[str] = [
        # ── Technology & AI Feeds (High-diversity tech news) ──────────
        "https://tldr.tech/api/rss/tech",
        "https://tldr.tech/api/rss/ai",
        "https://techcrunch.com/feed/",
        "https://www.theverge.com/rss/index.xml",
        "https://feeds.arstechnica.com/arstechnica/index",
        "https://www.wired.com/feed/rss",
        "https://www.engadget.com/rss.xml",
        "https://www.technologyreview.com/feed/",
        "https://www.bleepingcomputer.com/feed/",
        "http://rss.slashdot.org/Slashdot/slashdotMain",
        # ── The Hindu ────────────────────────────────────────────────
        "https://www.thehindu.com/feeder/default.rss",
        "https://www.thehindu.com/business/feeder/default.rss",
        "https://www.thehindu.com/sci-tech/technology/feeder/default.rss",
        "https://www.thehindu.com/education/feeder/default.rss",
        # ── NDTV ─────────────────────────────────────────────────────
        "https://feeds.feedburner.com/ndtvnews-top-stories",
        "https://feeds.feedburner.com/ndtvnews-india-news",
        "https://feeds.feedburner.com/ndtvprofit-latest",
        # ── Times of India ───────────────────────────────────────────
        "https://timesofindia.indiatimes.com/rssfeedstopstories.cms",
        "https://timesofindia.indiatimes.com/rssfeeds/1898055.cms",
        "https://timesofindia.indiatimes.com/rssfeeds/66949542.cms",
        # ── Indian Express ───────────────────────────────────────────
        "https://indianexpress.com/section/india/feed/",
        "https://indianexpress.com/section/business/feed/",
        "https://indianexpress.com/section/technology/feed/",
        # ── Mint ─────────────────────────────────────────────────────
        "https://www.livemint.com/rss/news",
        "https://www.livemint.com/rss/markets",
        # ── Economic Times ───────────────────────────────────────────
        "https://economictimes.indiatimes.com/rssfeedsdefault.cms",
        "https://economictimes.indiatimes.com/markets/rssfeeds/1977021501.cms",
        # ── Hindustan Times ──────────────────────────────────────────
        "https://www.hindustantimes.com/feeds/rss/india-news/rssfeed.xml",
        # ── India Today ──────────────────────────────────────────────
        "https://www.indiatoday.in/rss/home",
        # ── Scroll.in ────────────────────────────────────────────────
        "https://feeds.feedburner.com/ScrollinArticles.rss",
    ]
    landing_pages: list[str] = [
        "https://www.thehindu.com/",
        "https://www.ndtv.com/india",
        "https://timesofindia.indiatimes.com/",
        "https://indianexpress.com/",
        "https://www.livemint.com/",
        "https://www.indiatoday.in/",
    ]
    return rss_feed_urls, landing_pages


def fetch_news() -> list[dict]:
    """
    Collect category-tagged articles from every configured source.

    Each fetcher iterates over all categories in ``CATEGORIES``, keyword-
    filters the raw entries, and stamps each result with a ``"category"``
    field.  Results from all fetchers are merged into one flat list.

    Returns
    -------
    list[dict]
        Standardised article dicts, each containing:
          title, url, content_snippet, source, category
    """
    logger.info(
        "─── FETCH  ── %d categories (Tech: min %d/max %d, others: max %d) "
        "(run ceiling: %d total) ───",
        len(CATEGORIES),
        MIN_TECH_ARTICLES_PER_FETCH,
        MAX_TECH_ARTICLES_PER_FETCH,
        MAX_ARTICLES_PER_CATEGORY,
        MAX_TOTAL_ARTICLES_PER_RUN,
    )

    rss_feed_urls, landing_pages = _load_sources()

    rss_fetcher  = RSSFetcher(feed_urls=rss_feed_urls, categories=CATEGORIES)
    hn_fetcher   = NewsAPIFetcher(categories=CATEGORIES)
    web_scraper  = WebScraperFetcher(landing_urls=landing_pages, categories=CATEGORIES)

    all_articles: list[dict] = []
    for fetcher in (rss_fetcher, hn_fetcher, web_scraper):
        all_articles.extend(fetcher.fetch())

    # ── Sort by freshness so newest articles fill category budgets first ──
    def _pub_ts(art: dict) -> float:
        """Parse published_at into epoch seconds; undated articles sort last."""
        raw = art.get("published_at", "")
        if not raw:
            return 0.0
        try:
            from datetime import datetime, timezone
            ts = datetime.fromisoformat(raw.replace("Z", "+00:00"))
            if ts.tzinfo is None:
                ts = ts.replace(tzinfo=timezone.utc)
            return ts.timestamp()
        except (ValueError, TypeError):
            return 0.0

    all_articles.sort(key=_pub_ts, reverse=True)
    logger.info(
        "─── FETCH  ── sorted %d articles by freshness (newest first) ───",
        len(all_articles),
    )

    # Enforce category budgets and source diversity across all fetchers
    seen_urls = set()
    category_counts: dict[str, int] = {}
    category_source_counts: dict[tuple[str, str], int] = {}
    capped_articles: list[dict] = []
    remaining_tech_candidates: list[dict] = []

    for article in all_articles:
        cat = article.get("category", "Unknown")
        url = article.get("url")
        src = (article.get("source") or "Unknown").strip()
        
        # Mandatory field validation
        if not article.get("title") or not url or not article.get("content_snippet") or cat == "Unknown":
            continue

        # Prevent duplicate URLs from crashing the Supabase batch upsert
        if url in seen_urls:
            continue

        max_for_cat = get_max_articles_for_category(cat)
        max_per_src = get_max_articles_per_source_for_category(cat)

        current_cat_count = category_counts.get(cat, 0)
        current_src_count = category_source_counts.get((cat, src), 0)

        if current_cat_count < max_for_cat and current_src_count < max_per_src:
            capped_articles.append(article)
            category_counts[cat] = current_cat_count + 1
            category_source_counts[(cat, src)] = current_src_count + 1
            seen_urls.add(url)
        elif cat == "Technology" and url not in seen_urls:
            remaining_tech_candidates.append(article)

    # ── Backfill pass for Technology: ensure >= MIN_TECH_ARTICLES_PER_FETCH (10) ──
    if category_counts.get("Technology", 0) < MIN_TECH_ARTICLES_PER_FETCH:
        for article in remaining_tech_candidates:
            if category_counts.get("Technology", 0) >= MIN_TECH_ARTICLES_PER_FETCH:
                break
            url = article.get("url")
            if url in seen_urls:
                continue
            src = (article.get("source") or "Unknown").strip()
            # Allow up to 3 per source during backfill if needed to reach target 10
            if category_source_counts.get(("Technology", src), 0) < 3:
                capped_articles.append(article)
                category_counts["Technology"] = category_counts.get("Technology", 0) + 1
                category_source_counts[("Technology", src)] = category_source_counts.get(("Technology", src), 0) + 1
                seen_urls.add(url)

    logger.info(
        "─── FETCH COMPLETE  ── %d total article(s) kept across %d categories (Tech: %d articles from %s) ──",
        len(capped_articles),
        len(CATEGORIES),
        category_counts.get("Technology", 0),
        [s for (c, s), cnt in category_source_counts.items() if c == "Technology"],
    )
    return capped_articles


def _load_maharashtra_sources() -> list[str]:
    """
    Load Marathi RSS feed URLs from ``sources.yaml`` under ``maharashtra_rss_feeds``.

    Falls back to built-in verified Marathi feeds if not present.
    """
    sources_path = Path(__file__).parent / "sources.yaml"
    if sources_path.exists():
        try:
            with sources_path.open("r", encoding="utf-8") as fh:
                data = yaml.safe_load(fh) or {}
            feeds = data.get("maharashtra_rss_feeds", []) or []
            if feeds:
                logger.info(
                    "[Config] Loaded %d Maharashtra RSS feeds from sources.yaml",
                    len(feeds),
                )
                return feeds
        except Exception as exc:
            logger.warning(
                "[Config] Could not read maharashtra_rss_feeds from sources.yaml: %s", exc
            )

    return [
        "https://news.google.com/rss/search?q=महाराष्ट्र&hl=mr&gl=IN&ceid=IN:mr",
        "https://news.google.com/rss/search?q=maharashtra+news&hl=mr&gl=IN&ceid=IN:mr",
        "https://marathi.abplive.com/news/maharashtra/feed",
        "https://marathi.abplive.com/home/feed",
        "https://www.tv9marathi.com/maharashtra/feed",
        "https://www.tv9marathi.com/feed",
        "https://www.saamtv.com/feed",
        "https://www.lokmat.com/rss/mumbai.xml",
        "https://pudhari.news/feed",
    ]


def fetch_maharashtra_news() -> list[dict]:
    """
    Collect at least 10 news articles in Marathi from Maharashtra sources.

    Returns
    -------
    list[dict]
        Standardised article dicts in Marathi.
    """
    feeds = _load_maharashtra_sources()
    logger.info(
        "─── FETCH MAHARASHTRA  ── %d feeds (target >= %d articles) ───",
        len(feeds),
        MIN_MAHARASHTRA_ARTICLES_PER_FETCH,
    )
    fetcher = MaharashtraRSSFetcher(feed_urls=feeds)
    articles = fetcher.fetch()
    logger.info(
        "─── FETCH MAHARASHTRA COMPLETE ── %d Marathi article(s) retrieved ───",
        len(articles),
    )
    return articles



# ---------------------------------------------------------------------------
# Stage 2 + 3 — Sequential Analyse → Save loop
# ---------------------------------------------------------------------------

def process_and_save(
    raw_articles: list[dict],
    db_client: Any = None,
) -> dict:
    """
    Process and persist articles one at a time in a strict sequential loop.

    Parameters
    ----------
    raw_articles : list[dict]
        The flat list of category-tagged raw articles from ``fetch_news()``.
    db_client : supabase.Client, optional
        A shared Supabase client.  If None, a new client is created internally.

    Returns
    -------
    dict
        Metrics dict with keys: fetched, wrangled, saved, skipped.
    """
    _empty_metrics = {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}

    if not raw_articles:
        logger.info("No articles to process — pipeline complete.")
        return _empty_metrics

    # Initialise LLM
    try:
        model = initialize_llm()
    except EnvironmentError as exc:
        logger.error("Cannot initialise LLM — aborting. Error: %s", exc)
        return _empty_metrics

    # Reuse caller's client if provided, otherwise create one
    if db_client is None:
        try:
            db_client = get_supabase_client()
        except EnvironmentError as exc:
            logger.error("Cannot initialise Supabase — aborting. Error: %s", exc)
            return _empty_metrics

    fetched_count = len(raw_articles)
    # ── Global run cap ─────────────────────────────────────────────────────
    if MAX_TOTAL_ARTICLES_PER_RUN > 0 and len(raw_articles) > MAX_TOTAL_ARTICLES_PER_RUN:
        logger.info(
            "  [Cap] Trimming %d → %d articles (MAX_TOTAL_ARTICLES_PER_RUN=%d)",
            len(raw_articles), MAX_TOTAL_ARTICLES_PER_RUN, MAX_TOTAL_ARTICLES_PER_RUN,
        )
        raw_articles = raw_articles[:MAX_TOTAL_ARTICLES_PER_RUN]

    # ── Dedup cache — loaded once, all checks are in-memory ───────────────
    logger.info("─── DEDUP CACHE  ── pre-loading 24h seen articles… ───")
    dedup = DedupCache(db_client)

    logger.info("─── WRANGLE  ── standardizing and scoring articles… ───")
    raw_articles = wrangle_articles(raw_articles, dedup_cache=dedup)
    wrangled_count = len(raw_articles)

    logger.info(
        "─── PROCESS + SAVE  ── %d article(s) to process "
        "(max %d/category, run ceiling %d) ────",
        wrangled_count, MAX_ARTICLES_PER_CATEGORY, MAX_TOTAL_ARTICLES_PER_RUN,
    )

    saved_count   = 0
    skipped_count = 0
    total         = wrangled_count

    # Buffer for batch DB saves.  Flushed every BATCH_SIZE articles.
    batch_buffer:  list[dict] = []

    def _flush_batch() -> None:
        """Flush the current batch buffer to Supabase in one round-trip."""
        nonlocal saved_count
        if not batch_buffer:
            return
        s, _ = save_articles_batch(client=db_client, articles=batch_buffer)
        saved_count += s
        batch_buffer.clear()

    for index, article in enumerate(raw_articles, start=1):
        category = article.get("category", "Unknown")
        title    = article.get("title", "Unknown")
        url      = article.get("url", "")
        source   = article.get("source", "")

        logger.info(
            "  [%s] (%d/%d) Processing: %s",
            category,
            index,
            total,
            title,
        )

        # ── Step A: AI analysis ──────────────────────────────────────
        analysis = analyze_article(article=article, model=model)

        if analysis is None:
            logger.warning(
                "  [%s] (%d/%d) Skipped (AI failed): %s",
                category,
                index,
                total,
                title,
            )
            skipped_count += 1
            continue

        # ── Step B: Build the enriched record ────────────────────────
        enriched = {
            "title":            analysis["clean_title"],
            "url":              article.get("url", ""),
            "source":           article.get("source", ""),
            "category":         category,
            "overview":         analysis["overview"],
            "topic_of_news":    analysis["topic_of_news"],
            "image_url":        article.get("image_url", ""),
            "published_at":     article.get("published_at", ""),
            "is_breaking":      article.get("is_breaking", False),
        }

        # ── Step C: Buffer for batch save ─────────────────────────────
        # Register in the dedup cache immediately so intra-run duplicates
        # are caught even before the batch is flushed to the database.
        batch_buffer.append(enriched)
        dedup.mark_seen(title=title, url=url)
        logger.info(
            "  [%s] (%d/%d) Queued for save ✓ — %s",
            category,
            index,
            total,
            title,
        )

        # ── Step D: Flush batch when it reaches BATCH_SIZE ───────────
        flush_size = BATCH_SIZE if BATCH_SIZE > 0 else total  # 0 = end-only
        if len(batch_buffer) >= flush_size:
            logger.info(
                "  [Batch] Flushing %d article(s) to Supabase…",
                len(batch_buffer),
            )
            _flush_batch()

        # ── Step E: Rate-limit pause ─────────────────────────────────
        if index < total:
            time.sleep(INTER_ARTICLE_SLEEP)

    # ── Flush any remaining articles in the buffer ────────────────────────
    if batch_buffer:
        logger.info(
            "  [Batch] Final flush: %d article(s) remaining…",
            len(batch_buffer),
        )
        _flush_batch()

    logger.info(
        "─── PROCESS + SAVE COMPLETE  ── %d saved / %d skipped / %d total ──",
        saved_count, skipped_count, total,
    )
    return {"fetched": fetched_count, "wrangled": wrangled_count, "saved": saved_count, "skipped": skipped_count}


def process_and_save_maharashtra(
    raw_articles: list[dict],
    db_client: Any = None,
) -> dict:
    """
    Wrangle, analyze with LLM in Marathi, and persist articles into the
    ``maharashtra_articles`` table.

    Parameters
    ----------
    raw_articles : list[dict]
        Raw article dicts from ``fetch_maharashtra_news()``.
    db_client : supabase.Client, optional
        A shared or dedicated Supabase client for Maharashtra news.

    Returns
    -------
    dict
        Metrics dict with fetched, wrangled, saved, skipped counts.
    """
    _empty_metrics = {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}

    if not raw_articles:
        logger.info("[Maharashtra] No articles to process — skipping.")
        return _empty_metrics

    # Initialise LLM
    try:
        model = initialize_llm()
    except EnvironmentError as exc:
        logger.error("[Maharashtra] Cannot initialise LLM — aborting. Error: %s", exc)
        return _empty_metrics

    # Initialise Supabase client
    if db_client is None:
        try:
            db_client = get_maharashtra_supabase_client()
        except EnvironmentError as exc:
            logger.error("[Maharashtra] Cannot initialise Supabase — aborting. Error: %s", exc)
            return _empty_metrics

    fetched_count = len(raw_articles)

    # Pre-load seen articles from maharashtra_articles table
    logger.info("─── DEDUP CACHE (MAHARASHTRA)  ── pre-loading seen articles… ───")
    dedup = DedupCache(db_client, table_name=MAHARASHTRA_TABLE_NAME)

    logger.info("─── WRANGLE (MAHARASHTRA)  ── standardizing and verifying Marathi… ───")
    raw_articles = wrangle_maharashtra_articles(raw_articles, dedup_cache=dedup)
    wrangled_count = len(raw_articles)

    logger.info(
        "─── PROCESS + SAVE (MAHARASHTRA)  ── %d Marathi article(s) to process ────",
        wrangled_count,
    )

    saved_count = 0
    skipped_count = 0
    total = wrangled_count
    batch_buffer: list[dict] = []

    def _flush_batch() -> None:
        nonlocal saved_count
        if not batch_buffer:
            return
        s, _ = save_maharashtra_articles_batch(client=db_client, articles=batch_buffer)
        saved_count += s
        batch_buffer.clear()

    for index, article in enumerate(raw_articles, start=1):
        title = article.get("title", "Unknown")
        url = article.get("url", "")
        source = article.get("source", "")

        logger.info(
            "  [Maharashtra] (%d/%d) Analysing: %s",
            index,
            total,
            title[:60],
        )

        analysis = analyze_maharashtra_article(article=article, model=model)

        if analysis is None:
            logger.warning(
                "  [Maharashtra] (%d/%d) Skipped (AI failed): %s",
                index,
                total,
                title[:60],
            )
            skipped_count += 1
            continue

        enriched = {
            "title":         analysis["clean_title"],
            "url":           article.get("url", ""),
            "source":        source,
            "category":      article.get("category", "Maharashtra"),
            "overview":      analysis["overview"],
            "topic_of_news": analysis["topic_of_news"],
            "image_url":     article.get("image_url", ""),
            "published_at":  article.get("published_at", ""),
            "language":      "mr",
            "is_breaking":   article.get("is_breaking", False),
        }

        batch_buffer.append(enriched)
        dedup.mark_seen(title=title, url=url)
        logger.info(
            "  [Maharashtra] (%d/%d) Queued for save ✓ — %s",
            index,
            total,
            enriched["title"][:60],
        )

        flush_size = BATCH_SIZE if BATCH_SIZE > 0 else total
        if len(batch_buffer) >= flush_size:
            logger.info("  [Batch-MH] Flushing %d Maharashtra article(s) to database…", len(batch_buffer))
            _flush_batch()

        if index < total:
            time.sleep(INTER_ARTICLE_SLEEP)

    if batch_buffer:
        logger.info("  [Batch-MH] Final flush: %d article(s) remaining…", len(batch_buffer))
        _flush_batch()

    logger.info(
        "─── MAHARASHTRA PROCESS + SAVE COMPLETE  ── %d saved / %d skipped / %d total ──",
        saved_count,
        skipped_count,
        total,
    )
    return {
        "fetched": fetched_count,
        "wrangled": wrangled_count,
        "saved": saved_count,
        "skipped": skipped_count,
    }



# ---------------------------------------------------------------------------
# Orchestrator
# ---------------------------------------------------------------------------

def run_article_pipeline() -> None:
    """
    Fast-loop pipeline — runs every 10 minutes via worker.py.

    Stage 1  — Fetch all category-tagged articles from RSS + web + HN.
    Stage 2+3 — Sequentially analyse (LLM) and save each new article.
    Stage 4   — Refresh the 12 curated headlines (zero LLM cost).
    Stage 5   — Record this run in pipeline_runs history table.
    """
    from database import save_pipeline_run
    from datetime import datetime, timezone as _tz

    logger.info("══════════ Article Pipeline — started ══════════")
    logger.info("Categories: %s", ", ".join(CATEGORIES))

    pipeline_started_at = datetime.now(_tz.utc)
    pipeline_error: str | None = None

    # Create one Supabase client — reused across all stages this cycle
    try:
        db_client = get_supabase_client()
    except EnvironmentError as exc:
        logger.error("Cannot initialise Supabase — aborting pipeline. Error: %s", exc)
        return

    metrics = {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}
    try:
        raw_articles = fetch_news()
        metrics = process_and_save(raw_articles, db_client=db_client)
    except Exception as exc:
        pipeline_error = f"{type(exc).__name__}: {exc}"
        logger.error("Pipeline error in fetch/process stage: %s", pipeline_error)

    # ── Maharashtra Marathi News Stage ─────────────────────────────────
    mh_metrics = {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}
    try:
        logger.info("─── MAHARASHTRA NEWS  ── fetching and processing Marathi news ───")
        mh_raw = fetch_maharashtra_news()
        mh_client = get_maharashtra_supabase_client()
        mh_metrics = process_and_save_maharashtra(mh_raw, db_client=mh_client)
        metrics["maharashtra_saved"] = mh_metrics["saved"]
        metrics["fetched"] += mh_metrics.get("fetched", 0)
        metrics["wrangled"] += mh_metrics.get("wrangled", 0)
        metrics["saved"] += mh_metrics.get("saved", 0)
        metrics["skipped"] += mh_metrics.get("skipped", 0)
    except Exception as exc:
        logger.error("Pipeline error in Maharashtra stage: %s", exc)

    try:
        logger.info("─── HEADLINES  ── refreshing 12 curated headlines ───")

        extract_and_save_headlines(db_client)
    except Exception as exc:
        logger.error("Could not run headlines extraction. Error: %s", exc)

    try:
        logger.info("─── MAHARASHTRA HEADLINES  ── refreshing curated Maharashtra headlines ───")
        mh_client = get_maharashtra_supabase_client()
        extract_and_save_maharashtra_headlines(mh_client)
    except Exception as exc:
        logger.error("Could not run Maharashtra headlines extraction. Error: %s", exc)

    try:
        logger.info("─── TRENDING TOPICS  ── computing trending topics (zero LLM) ───")
        from trending_extractor import extract_and_save_trending
        extract_and_save_trending(db_client)
    except Exception as exc:
        logger.error("Could not run trending topics extraction. Error: %s", exc)

    pipeline_finished_at = datetime.now(_tz.utc)
    duration_secs = (pipeline_finished_at - pipeline_started_at).total_seconds()

    # ── Record this cycle in the pipeline_runs history table ────────────
    try:
        save_pipeline_run(db_client, {
            "started_at":          pipeline_started_at.isoformat(),
            "finished_at":         pipeline_finished_at.isoformat(),
            "articles_fetched":    metrics["fetched"],
            "articles_wrangled":   metrics["wrangled"],
            "articles_saved":      metrics["saved"],
            "articles_skipped":    metrics["skipped"],
            "status":              "error" if pipeline_error else "success",
            "error_message":       pipeline_error,
            "duration_seconds":    round(duration_secs, 2),
        })
    except Exception as exc:
        logger.warning("Could not record pipeline run history. Error: %s", exc)

    # ── Structured metrics summary (logged as JSON for easy parsing) ──────
    logger.info(
        "══════════ Article Pipeline — finished | metrics: %s ══════════",
        json.dumps(metrics),
    )


def run_features_pipeline() -> None:
    """
    Daily editorial features — runs once per day.

    Each feature has a built-in daily guard (DB check) so calling this
    multiple times is safe — it will just skip if already done today.

    Stage 6  — The Divide       (debate card, 1 story/day)
    """
    logger.info("══════════ Daily Features Pipeline — started ══════════")

    db_client = get_supabase_client()


    try:
        logger.info("─── THE DIVIDE ── daily debate card (once/day) ───")
        from divide_extractor import extract_and_save_divide
        extract_and_save_divide(db_client)
    except Exception as exc:
        logger.error("Could not run The Divide extraction. Error: %s", exc)

    try:
        logger.info("─── TTL CLEANUP  ── deleting articles older than 50 days ───")
        from database import cleanup_old_articles
        deleted = cleanup_old_articles(db_client, days=50)
        logger.info("─── TTL CLEANUP  ── deleted %d old rows ───", deleted)
    except Exception as exc:
        logger.error("Could not run TTL cleanup. Error: %s", exc)

    logger.info("══════════ Daily Features Pipeline — finished ══════════")


def run_maharashtra_pipeline(db_client: Any = None) -> dict:
    """
    Standalone runner for the Maharashtra Marathi news pipeline.
    Fetches >= 10 articles, validates Marathi, generates Marathi AI summaries,
    and persists into the ``maharashtra_articles`` table.
    """
    logger.info("══════════ Maharashtra News Pipeline — started ══════════")
    if db_client is None:
        try:
            db_client = get_maharashtra_supabase_client()
        except EnvironmentError as exc:
            logger.error("Cannot initialise Supabase for Maharashtra — aborting: %s", exc)
            return {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}

    metrics = {"fetched": 0, "wrangled": 0, "saved": 0, "skipped": 0}
    try:
        raw_articles = fetch_maharashtra_news()
        metrics = process_and_save_maharashtra(raw_articles, db_client=db_client)
        extract_and_save_maharashtra_headlines(db_client)
    except Exception as exc:
        logger.error("Error in Maharashtra news pipeline: %s", exc, exc_info=True)

    logger.info(
        "══════════ Maharashtra News Pipeline — finished | metrics: %s ══════════",
        json.dumps(metrics),
    )
    return metrics


def run_pipeline() -> None:
    """Run all stages end-to-end (--mode all, local dev, manual testing)."""
    run_article_pipeline()
    run_features_pipeline()


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="NewsBack pipeline runner")
    parser.add_argument(
        "--mode",
        choices=["articles", "features", "maharashtra", "all"],
        default="all",
        help=(
            "articles    — Standard categories + Maharashtra news + headlines (every 10-30 min).\n"
            "maharashtra — Dedicated Maharashtra Marathi news pipeline only.\n"
            "features    — The Divide only (once daily).\n"
            "all         — Full pipeline, all stages (default for local dev)."
        ),
    )
    args = parser.parse_args()

    try:
        if args.mode == "articles":
            run_article_pipeline()
        elif args.mode == "maharashtra":
            run_maharashtra_pipeline()
        elif args.mode == "features":
            run_features_pipeline()
        else:
            run_pipeline()
    except Exception as exc:
        logger.critical(
            "Unhandled exception — pipeline aborted. Error: %s",
            exc,
            exc_info=True,
        )
        sys.exit(1)

