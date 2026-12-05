"""
headlines_extractor.py
----------------------
Headlines Curation Module for the News Curation Agent.

Selects exactly 12 diverse, high-quality news headlines from the already processed
articles in the ``articles`` table and saves them to the ``headlines`` table.

Scoring algorithm
~~~~~~~~~~~~~~~~
recency  (weight 0.40) — freshness bonus: 1.0 if < 3 h old, decaying to 0.2 at 24 h.
source   (weight 0.30) — editorial quality tier (Tier 1 / Tier 2 / other).
richness (weight 0.30) — normalised length of the generated overview field.

Zero-LLM cost design
~~~~~~~~~~~~~~~~~~~
Articles in the database are already cleaned, normalized, and summarized by the LLM
during the main pipeline run. Therefore, this module requires ZERO extra LLM calls,
minimizing operational costs while maintaining exceptional quality and topic diversity.
"""

from __future__ import annotations

import logging
from datetime import datetime, timedelta, timezone
from typing import Any

from supabase import Client

from config import (
    SOURCE_TIER_1,
    SOURCE_TIER_2,
    MAHARASHTRA_TABLE_NAME,
    MAHARASHTRA_HEADLINES_PER_RUN,
    MAHARASHTRA_SOURCE_TIER_1,
    MAHARASHTRA_SOURCE_TIER_2,
)

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Number of headlines to extract per run
HEADLINES_PER_RUN = 12

# ---------------------------------------------------------------------------
# Candidate fetching
# ---------------------------------------------------------------------------

def fetch_candidate_articles(client: Client, lookback_hours: int = 3) -> list[dict[str, Any]]:
    """
    Fetch recently stored articles from the ``articles`` table.
    
    If fewer than 12 articles are returned (e.g. during local tests or fresh db),
    automatically falls back to fetching the 50 most recent articles.
    """
    cutoff = (
        datetime.now(timezone.utc) - timedelta(hours=lookback_hours)
    ).isoformat()

    try:
        response = (
            client.table("articles")
            .select("*")
            .gte("created_at", cutoff)
            .order("published_at", desc=True)
            .execute()
        )
        articles = response.data or []
        logger.info(
            "[Headlines] Fetched %d candidate articles from last %dh lookback window.",
            len(articles),
            lookback_hours,
        )
        
        # Fallback if too few articles in the window
        if len(articles) < 12:
            logger.info(
                "[Headlines] Under 12 articles in %dh window. Fetching 50 most recent articles as fallback...",
                lookback_hours,
            )
            fallback_resp = (
                client.table("articles")
                .select("*")
                .order("published_at", desc=True)
                .limit(50)
                .execute()
            )
            articles = fallback_resp.data or []
            logger.info("[Headlines] Fallback fetched %d candidate articles.", len(articles))
            
        return articles
    except Exception as exc:
        logger.error(
            "[Headlines] Failed to fetch candidate articles. Error: %s", exc
        )
        return []

# ---------------------------------------------------------------------------
# Candidate scoring
# ---------------------------------------------------------------------------

def _recency_score(article: dict[str, Any]) -> float:
    """
    Return a freshness bonus in [0.1, 1.0].
    
    Articles published/created within the last 1 hour score 1.0.
    Linear decay down to 0.1 at 3 hours.
    """
    raw_ts = article.get("published_at") or article.get("created_at") or ""
    if not raw_ts:
        return 0.1

    try:
        ts = datetime.fromisoformat(raw_ts.replace("Z", "+00:00"))
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=timezone.utc)
        age_hours = (datetime.now(timezone.utc) - ts).total_seconds() / 3600.0
    except (ValueError, TypeError):
        return 0.1

    if age_hours <= 1.0:
        return 1.0
    if age_hours >= 3.0:
        return 0.1

    # Linear decay from 1.0 at 1h to 0.1 at 3h
    return 1.0 - (age_hours - 1.0) / 2.0 * 0.9


def _source_tier_score(article: dict[str, Any]) -> float:
    """Return 1.0 / 0.6 / 0.2 based on the article's source tier."""
    source = article.get("source", "") or ""
    lowered = source.lower()
    
    if any(t in lowered for t in SOURCE_TIER_1):
        return 1.0
    if any(t in lowered for t in SOURCE_TIER_2):
        return 0.6
    return 0.2


def _richness_score(article: dict[str, Any]) -> float:
    """Normalised text length of the LLM-generated overview, capped at 300 chars."""
    overview = article.get("overview", "") or ""
    return min(len(overview), 300) / 300.0


def score_headline_candidate(article: dict[str, Any]) -> float:
    """
    Compute a composite quality score for a single candidate article.
    
    40% Recency
    30% Source Tier
    30% Richness (Overview length)
    """
    s_rec = _recency_score(article)
    s_src = _source_tier_score(article)
    s_rich = _richness_score(article)

    score = (
        0.4 * s_rec
        + 0.3 * s_src
        + 0.3 * s_rich
    )
    return score

# ---------------------------------------------------------------------------
# Headline selection (diversity-aware)
# ---------------------------------------------------------------------------

def select_diverse_headlines(
    articles: list[dict[str, Any]], count: int = HEADLINES_PER_RUN
) -> list[dict[str, Any]]:
    """
    Select the most important and diverse articles for headline display.
    
    Applies a soft cap of 2 per category initially to ensure excellent
    representation across all 12 categories. Backfills from overflow if needed.
    """
    if len(articles) <= count:
        return sorted(articles, key=score_headline_candidate, reverse=True)

    # Sort candidates by composite score descending
    scored = sorted(articles, key=score_headline_candidate, reverse=True)

    category_counts: dict[str, int] = {}
    selected: list[dict[str, Any]] = []
    overflow: list[dict[str, Any]] = []

    # Step 1 — greedy selection with soft cap of 2 articles per category
    for art in scored:
        if len(selected) >= count:
            break
        category = art.get("category", "Unknown") or "Unknown"
        cat_count = category_counts.get(category, 0)
        if cat_count < 2:
            selected.append(art)
            category_counts[category] = cat_count + 1
        else:
            overflow.append(art)

    # Step 2 — backfill from overflow if still under the count limit
    for art in overflow:
        if len(selected) >= count:
            break
        selected.append(art)

    logger.info(
        "[Headlines] Selected %d/%d diverse articles (category distribution: %s)",
        len(selected),
        len(articles),
        dict(category_counts),
    )

    return selected

# ---------------------------------------------------------------------------
# Main orchestrator
# ---------------------------------------------------------------------------

def extract_and_save_headlines(db_client: Client) -> int:
    """
    Main function to curate and save 12 outstanding news headlines.
    
    1. Fetch recently saved and parsed articles from Supabase.
    2. Rank candidates using our composite score.
    3. Select 12 diverse articles applying soft category caps.
    4. Save the 12 selected headlines to the ``headlines`` table.
    
    Returns the number of headlines successfully saved.
    """
    logger.info("═══ Headlines Curation — started ═══")

    # Fetch candidates
    candidates = fetch_candidate_articles(db_client)
    if not candidates:
        logger.warning("[Headlines] No candidate articles found in database — skipping extraction")
        return 0

    # Deduplicate by url and title (case-insensitive) to prevent duplicates
    unique_candidates = []
    seen_urls = set()
    seen_titles = set()
    for c in candidates:
        url = c.get("url")
        title = (c.get("title") or "").strip().lower()
        if url and title:
            if url not in seen_urls and title not in seen_titles:
                seen_urls.add(url)
                seen_titles.add(title)
                unique_candidates.append(c)

    # Score and select the 12 most diverse high-quality headlines
    selected = select_diverse_headlines(unique_candidates, HEADLINES_PER_RUN)
    
    logger.info("[Headlines] Saving %d selected headlines...", len(selected))

    # Persist batch to the 'headlines' table
    from database import save_headlines_batch
    saved, failed = save_headlines_batch(db_client, selected)

    logger.info(
        "═══ Headlines Curation — complete (%d saved, %d failed) ═══",
        saved,
        failed,
    )

    return saved


# ---------------------------------------------------------------------------
# Maharashtra Headlines Curation
# ---------------------------------------------------------------------------

def fetch_maharashtra_candidate_articles(client: Client, lookback_hours: int = 3) -> list[dict[str, Any]]:
    """
    Fetch recently stored Maharashtra Marathi articles from the ``maharashtra_articles`` table.

    If fewer than MAHARASHTRA_HEADLINES_PER_RUN articles are returned, falls back
    to fetching the 30 most recent articles.
    """
    cutoff = (
        datetime.now(timezone.utc) - timedelta(hours=lookback_hours)
    ).isoformat()

    try:
        response = (
            client.table(MAHARASHTRA_TABLE_NAME)
            .select("*")
            .gte("created_at", cutoff)
            .order("published_at", desc=True)
            .execute()
        )
        articles = response.data or []
        logger.info(
            "[Headlines-MH] Fetched %d candidate articles from last %dh lookback window.",
            len(articles),
            lookback_hours,
        )

        if len(articles) < MAHARASHTRA_HEADLINES_PER_RUN:
            logger.info(
                "[Headlines-MH] Under %d articles in %dh window. Fetching 30 most recent articles as fallback...",
                MAHARASHTRA_HEADLINES_PER_RUN,
                lookback_hours,
            )
            fallback_resp = (
                client.table(MAHARASHTRA_TABLE_NAME)
                .select("*")
                .order("published_at", desc=True)
                .limit(30)
                .execute()
            )
            articles = fallback_resp.data or []
            logger.info("[Headlines-MH] Fallback fetched %d candidate articles.", len(articles))

        return articles
    except Exception as exc:
        logger.error(
            "[Headlines-MH] Failed to fetch Maharashtra candidate articles. Error: %s", exc
        )
        return []


def _maharashtra_source_tier_score(article: dict[str, Any]) -> float:
    """Return 1.0 / 0.6 / 0.2 based on premier Marathi news sources."""
    source = article.get("source", "") or ""
    lowered = source.lower()

    if any(t in lowered for t in MAHARASHTRA_SOURCE_TIER_1):
        return 1.0
    if any(t in lowered for t in MAHARASHTRA_SOURCE_TIER_2):
        return 0.6
    return 0.2


def score_maharashtra_headline_candidate(article: dict[str, Any]) -> float:
    """
    Compute a composite quality score for a Maharashtra headline candidate:
    40% Recency
    30% Premier Marathi Source Tier
    30% Richness (Overview length in Marathi)
    """
    s_rec = _recency_score(article)
    s_src = _maharashtra_source_tier_score(article)
    s_rich = _richness_score(article)

    return 0.4 * s_rec + 0.3 * s_src + 0.3 * s_rich


def select_diverse_maharashtra_headlines(
    articles: list[dict[str, Any]], count: int = MAHARASHTRA_HEADLINES_PER_RUN
) -> list[dict[str, Any]]:
    """
    Select diverse, high-scoring Maharashtra news articles for headlines.

    Applies a soft cap of 2 articles per source to avoid single-outlet dominance,
    then backfills from overflow.
    """
    if len(articles) <= count:
        return sorted(articles, key=score_maharashtra_headline_candidate, reverse=True)

    scored = sorted(articles, key=score_maharashtra_headline_candidate, reverse=True)

    source_counts: dict[str, int] = {}
    selected: list[dict[str, Any]] = []
    overflow: list[dict[str, Any]] = []

    # Step 1: soft cap of 2 articles per source to ensure publisher diversity
    for art in scored:
        if len(selected) >= count:
            break
        src = (art.get("source") or "Unknown").strip().lower()
        count_for_src = source_counts.get(src, 0)
        if count_for_src < 2:
            selected.append(art)
            source_counts[src] = count_for_src + 1
        else:
            overflow.append(art)

    # Step 2: backfill from overflow if needed
    for art in overflow:
        if len(selected) >= count:
            break
        selected.append(art)

    logger.info(
        "[Headlines-MH] Selected %d/%d diverse Maharashtra headlines (source distribution: %s)",
        len(selected),
        len(articles),
        dict(source_counts),
    )
    return selected


def extract_and_save_maharashtra_headlines(db_client: Client) -> int:
    """
    Curate and save top Maharashtra Marathi news headlines.

    1. Fetch recently saved articles from ``maharashtra_articles``.
    2. Rank candidates using composite freshness + source + richness scoring.
    3. Select diverse headlines across publishers.
    4. Save to ``maharashtra_headlines`` table in Supabase.

    Returns the number of headlines successfully saved.
    """
    logger.info("═══ Maharashtra Headlines Curation — started ═══")

    candidates = fetch_maharashtra_candidate_articles(db_client)
    if not candidates:
        logger.warning(
            "[Headlines-MH] No candidate articles found in '%s' table — skipping extraction",
            MAHARASHTRA_TABLE_NAME,
        )
        return 0

    # Deduplicate by url and title (case-insensitive)
    unique_candidates = []
    seen_urls = set()
    seen_titles = set()
    for c in candidates:
        url = c.get("url")
        title = (c.get("title") or "").strip().lower()
        if url and title:
            if url not in seen_urls and title not in seen_titles:
                seen_urls.add(url)
                seen_titles.add(title)
                unique_candidates.append(c)

    selected = select_diverse_maharashtra_headlines(unique_candidates, MAHARASHTRA_HEADLINES_PER_RUN)

    logger.info("[Headlines-MH] Saving %d selected Maharashtra headlines...", len(selected))

    from database import save_maharashtra_headlines_batch
    saved, failed = save_maharashtra_headlines_batch(db_client, selected)

    logger.info(
        "═══ Maharashtra Headlines Curation — complete (%d saved, %d failed) ═══",
        saved,
        failed,
    )
    return saved
