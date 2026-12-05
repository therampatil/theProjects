"""
fetchers.py
-----------
Modular news-fetching layer for the News Curation Agent.

Architecture
~~~~~~~~~~~~
BaseNewsFetcher   – abstract contract every fetcher must honour.
RSSFetcher        – reads RSS/Atom feeds via feedparser, filtered by category.
NewsAPIFetcher    – reads Hacker News top stories, filtered by category.
WebScraperFetcher – scrapes Indian news landing pages for full article text.

Indian news sources covered
~~~~~~~~~~~~~~~~~~~~~~~~~~~
RSS  : The Hindu, NDTV, Times of India, Indian Express, Mint,
       Economic Times, Business Standard, Hindustan Times,
       The Wire, Scroll.in
Web  : The Hindu, NDTV, Times of India, Indian Express, Mint,
       Business Standard
HN   : Hacker News (India-relevant tech / startup stories)

All fetchers accept a ``categories`` list and return a flat list of article
dicts.  Every dict carries a ``"category"`` key in addition to the original
standardised fields:

    {
        "title":           str,   # headline of the article
        "url":             str,   # canonical link to the full article
        "content_snippet": str,   # short summary / description
        "source":          str,   # human-readable name of the source
        "category":        str,   # one of config.CATEGORIES
        "image_url":       str,   # featured image URL (may be empty)
    }
"""

from __future__ import annotations

import logging
import concurrent.futures
from abc import ABC, abstractmethod

import feedparser      # RSS / Atom parsing
import requests        # HTTP for REST APIs
from bs4 import BeautifulSoup

# Local cleaner that extracts main article body text
from cleaner import extract_clean_body, extract_clean_body_with_raw, compute_content_hash
from image_extractor import extract_image_from_rss_entry, extract_image_from_url, extract_metadata_from_url

from config import (
    MAX_ARTICLES_PER_CATEGORY,
    MIN_ARTICLES_PER_CATEGORY,
    MAX_ARTICLES_PER_SOURCE_PER_CATEGORY,
    MIN_TECH_ARTICLES_PER_FETCH,
    MAX_TECH_ARTICLES_PER_FETCH,
    MAX_ARTICLES_PER_SOURCE_FOR_TECH,
    MAX_ARTICLE_AGE_HOURS,
    get_max_articles_for_category,
    get_min_articles_for_category,
    get_max_articles_per_source_for_category,
    RSS_PREFETCH_WORKERS,
    WEB_PREFETCH_WORKERS,
)

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Maximum articles to pull from each individual feed / API source.
MAX_ARTICLES_PER_SOURCE: int = 5

# Hacker News Firebase REST API endpoints.
HN_TOP_STORIES_URL: str = "https://hacker-news.firebaseio.com/v0/topstories.json"
HN_ITEM_URL: str        = "https://hacker-news.firebaseio.com/v0/item/{item_id}.json"

# How many candidate HN story IDs to fetch before keyword-filtering.
# Kept small (30) so the parallel fetch completes in ~2–3 s instead of
# the 30+ s that 200 sequential requests required.
HN_CANDIDATE_POOL: int = 30

# Max workers for the parallel HN item fetch.
HN_FETCH_WORKERS: int = 10

# Seconds to wait before giving up on a network request.
REQUEST_TIMEOUT: int = 10

# ---------------------------------------------------------------------------
# Type alias
# ---------------------------------------------------------------------------

Article = dict[str, str]

# ---------------------------------------------------------------------------
# Source name cleanup mapping
# ---------------------------------------------------------------------------

# Mapping of long source names to short, clean versions
SOURCE_NAME_MAP = {
    "The Hindu: Latest News today from India and the World, Breaking news, Top Headlines and Trending News Videos.": "The Hindu",
    "Union Budget 2026 latest news, Key Announcements, Income Tax and Policy Changes | The Hindu": "The Hindu",
    "Technology News Today, Latest Tech News | The Hindu": "The Hindu",
    "Education News Today | The Hindu": "The Hindu",
    "NDTV News - Special": "NDTV",
    "NDTV Profit": "NDTV Profit",
    "Times of India": "Times of India",
    "The Indian Express": "Indian Express",
    "Mint - Business & Financial News, Mutual Funds, Personal Finance": "Mint",
    "Hindustan Times": "Hindustan Times",
    "India Today": "India Today",
    "Scroll.in": "Scroll.in",
    "Economic Times": "Economic Times",
    "Business Standard": "Business Standard",
    "Hacker News": "Hacker News",
}


def clean_source_name(raw_source: str, feed_url: str = "") -> str:
    """
    Clean and shorten source names for better display.
    
    Checks against SOURCE_NAME_MAP for exact matches, then falls back
    to extracting domain name from URLs or matching known publication patterns.
    """
    if raw_source in SOURCE_NAME_MAP:
        return SOURCE_NAME_MAP[raw_source]
    
    combined = f"{raw_source} {feed_url}".lower()
    
    if "the hindu" in combined:
        return "The Hindu"
    elif "ndtv" in combined and "profit" in combined:
        return "NDTV Profit"
    elif "ndtv" in combined:
        return "NDTV"
    elif "times of india" in combined or "timesofindia" in combined:
        return "Times of India"
    elif "indian express" in combined or "indianexpress" in combined:
        return "Indian Express"
    elif "mint" in combined or "livemint" in combined:
        return "Mint"
    elif "economic times" in combined or "economictimes" in combined:
        return "Economic Times"
    elif "business standard" in combined:
        return "Business Standard"
    elif "hindustan times" in combined or "hindustantimes" in combined:
        return "Hindustan Times"
    elif "india today" in combined or "indiatoday" in combined:
        return "India Today"
    elif "scroll" in combined:
        return "Scroll.in"
    elif "wired" in combined:
        return "Wired"
    elif "the wire" in combined or "thewire" in combined or combined.strip() == "wire":
        return "The Wire"
    elif "hacker" in combined or "ycombinator" in combined:
        return "Hacker News"
    elif "tldr" in combined and "ai" in combined:
        return "TLDR AI"
    elif "tldr" in combined:
        return "TLDR Tech"
    elif "techcrunch" in combined:
        return "TechCrunch"
    elif "the verge" in combined or "theverge" in combined:
        return "The Verge"
    elif "arstechnica" in combined or "ars technica" in combined:
        return "Ars Technica"
    elif "engadget" in combined:
        return "Engadget"
    elif "technologyreview" in combined or "technology review" in combined or "mit tech review" in combined:
        return "MIT Tech Review"
    elif "bleepingcomputer" in combined:
        return "BleepingComputer"
    elif "slashdot" in combined:
        return "Slashdot"
    elif "abp" in combined or "abplive" in combined:
        return "ABP Majha"
    elif "tv9" in combined:
        return "TV9 Marathi"
    elif "saam" in combined:
        return "Saam TV"
    elif "lokmat" in combined:
        return "Lokmat"
    elif "loksatta" in combined:
        return "Loksatta"
    elif "maharashtra times" in combined or "maharashtratimes" in combined:
        return "Maharashtra Times"
    elif "sakal" in combined or "esakal" in combined:
        return "Sakal"
    elif "pudhari" in combined:
        return "Pudhari"
    elif "google" in combined:
        return "Google News Marathi"
    
    # If it's a URL, extract domain
    if raw_source.startswith("http"):
        try:
            from urllib.parse import urlparse
            domain = urlparse(raw_source).netloc
            # Remove www. prefix
            domain = domain.replace("www.", "")
            # Capitalize first letter
            return domain.split(".")[0].capitalize()
        except Exception:
            pass
    
    # Last resort: return first 30 chars
    return raw_source[:30].strip()


# ---------------------------------------------------------------------------
# Category keyword map
# ---------------------------------------------------------------------------
# Each category maps to a set of lowercase keywords.  An article is considered
# relevant to a category if its title or snippet contains at least one keyword.
# Extend these lists freely to improve precision/recall.

CATEGORY_KEYWORDS: dict[str, list[str]] = {
    "Law": ["law", "supreme court", "high court", "legal", "justice", "verdict", "constitution"],
    "Business": ["business", "company", "industry", "corporate", "startup", "entrepreneur", "market"],
    "Technology": [
        "technology", "tech", "artificial intelligence", "ai", "software", "hardware",
        "gadget", "cyber", "robot", "cloud", "developer", "coding", "algorithm",
        "chip", "semiconductor", "model", "llm", "app", "digital", "data", "computing",
        "apple", "google", "microsoft", "meta", "nvidia", "openai", "anthropic"
    ],
    "Money": ["money", "finance", "economy", "stock", "investment", "tax", "banking", "wealth"],
    "Society": ["society", "culture", "community", "people", "lifestyle", "public", "social issue"],
    "Global": ["global", "world", "international", "foreign", "diplomacy", "geopolitics", "overseas"],
    "Environment": ["environment", "climate", "pollution", "sustainability", "green", "ecology", "nature", "wildlife"],
    "Career": ["career", "job", "employment", "hiring", "workplace", "resume", "interview", "salary"],
    "Social": ["social", "social media", "network", "viral", "trend", "influencer", "internet"],
    "Education": ["education", "school", "college", "university", "student", "exam", "learning", "degree", "academic"],
}

# Dedicated technology feeds whose articles are inherently classified as "Technology"
DEDICATED_TECH_SOURCES: set[str] = {
    "tldr", "tldr.tech", "techcrunch", "theverge", "the verge",
    "arstechnica", "ars technica", "wired", "engadget",
    "technologyreview", "mit tech review", "bleepingcomputer", "slashdot",
}


def _matches_category(text: str, category: str, source_or_url: str = "") -> bool:
    """
    Return True if ``text`` contains at least one keyword for ``category``,
    or if the source is a dedicated source for that category.
    """
    src_lower = source_or_url.lower()
    is_dedicated_tech = any(ts in src_lower for ts in DEDICATED_TECH_SOURCES)

    if category == "Technology" and is_dedicated_tech:
        return True

    lowered = text.lower()
    return any(kw in lowered for kw in CATEGORY_KEYWORDS.get(category, []))


# ---------------------------------------------------------------------------
# RSS entry freshness helpers
# ---------------------------------------------------------------------------

def _sort_entries_by_date(entries: list) -> list:
    """Sort RSS/Atom entries by publication date, newest first.

    Entries without a parseable date are placed at the end so dated
    (and therefore verifiably fresh) articles are always processed first.
    """
    import calendar

    def _ts(entry):
        pt = entry.get("published_parsed") or entry.get("updated_parsed")
        if pt:
            try:
                return calendar.timegm(pt)
            except (ValueError, OverflowError):
                pass
        return 0.0

    return sorted(entries, key=_ts, reverse=True)


def _entry_too_old(entry, max_age_hours: int) -> bool:
    """Return True if the RSS entry is older than *max_age_hours*.

    Undated entries (no ``published_parsed`` or ``updated_parsed``) are
    allowed through because we cannot determine their age.
    """
    if max_age_hours <= 0:
        return False
    import calendar
    import time as _time

    pt = entry.get("published_parsed") or entry.get("updated_parsed")
    if not pt:
        return False
    try:
        entry_epoch = calendar.timegm(pt)
        age_hours = (_time.time() - entry_epoch) / 3600.0
        return age_hours > max_age_hours
    except (ValueError, OverflowError):
        return False


# ---------------------------------------------------------------------------
# Base class
# ---------------------------------------------------------------------------

class BaseNewsFetcher(ABC):
    """
    Abstract base class for all news fetchers.

    Subclasses receive a ``categories`` list at construction time and must
    implement :meth:`fetch_for_category` to return articles tagged with the
    supplied category string.

    The public :meth:`fetch` method iterates over every category, calls
    :meth:`fetch_for_category`, enforces the min/max article bounds, and
    returns the flat merged list.
    """

    def __init__(self, categories: list[str]) -> None:
        if not categories:
            raise ValueError("At least one category must be supplied.")
        self._categories = categories

    # ------------------------------------------------------------------
    # Public orchestrator – same interface as before for callers
    # ------------------------------------------------------------------

    def fetch(self) -> list[Article]:
        """
        Pre-fetch ALL sources concurrently, then iterate over every category,
        collect articles, enforce per-source and per-category limits, and
        return a single flat list tagged by category.

        Limits applied (all configurable in config.py)
        -----------------------------------------------
        - Per source per category : MAX_ARTICLES_PER_SOURCE_PER_CATEGORY
        - Per category total      : MAX_ARTICLES_PER_CATEGORY
        - Minimum per category    : MIN_ARTICLES_PER_CATEGORY (warns if unmet)
        """
        # Subclasses may implement _prefetch() to download sources in parallel
        # before the category loop starts.  Default is a no-op.
        self._prefetch()

        all_articles: list[Article] = []

        for category in self._categories:
            max_for_cat = get_max_articles_for_category(category)
            min_for_cat = get_min_articles_for_category(category)
            max_per_src = get_max_articles_per_source_for_category(category)

            logger.info(
                "  [%s] Fetching category: %s  (budget: %d articles, per-source cap: %d)",
                self.__class__.__name__,
                category,
                max_for_cat,
                max_per_src,
            )
            try:
                articles = self.fetch_for_category(category)
            except Exception as exc:
                logger.warning(
                    "  [%s] Error fetching category '%s' — skipping. Error: %s",
                    self.__class__.__name__,
                    category,
                    exc,
                )
                articles = []

            # ── Per-source cap ─────────────────────────────────────────────
            # Group articles by source, allow at most max_per_src
            # from each, then flatten — preserves diversity across sources.
            source_counts: dict[str, int] = {}
            capped: list[Article] = []
            for art in articles:
                src = art.get("source", "")
                count = source_counts.get(src, 0)
                if count < max_per_src:
                    capped.append(art)
                    source_counts[src] = count + 1

            # ── Per-category hard cap ──────────────────────────────────────
            capped = capped[:max_for_cat]

            if len(capped) < min_for_cat:
                logger.warning(
                    "  [%s] Only %d article(s) found for '%s' "
                    "(minimum is %d). Sources: %s",
                    self.__class__.__name__,
                    len(capped),
                    category,
                    min_for_cat,
                    list(source_counts.keys()) or ["none"],
                )
            else:
                logger.info(
                    "  [%s] %d/%d article(s) kept for '%s'  "
                    "(sources: %s)",
                    self.__class__.__name__,
                    len(capped),
                    max_for_cat,
                    category,
                    list(source_counts.keys()),
                )

            all_articles.extend(capped)

        return all_articles

    # ------------------------------------------------------------------
    # Hook for subclasses — parallel pre-fetch
    # ------------------------------------------------------------------

    def _prefetch(self) -> None:
        """Called once at the start of fetch() before the category loop.

        Override in subclasses to download remote sources concurrently so
        that all subsequent fetch_for_category() calls are cache hits.
        Default implementation is a no-op.
        """

    # ------------------------------------------------------------------
    # Abstract method – subclasses implement this
    # ------------------------------------------------------------------

    @abstractmethod
    def fetch_for_category(self, category: str) -> list[Article]:
        """
        Fetch articles relevant to ``category`` from the underlying source.

        Parameters
        ----------
        category : str
            One of the strings from ``config.CATEGORIES``.

        Returns
        -------
        list[Article]
            Articles tagged with ``category``.  The base class will enforce
            ``MAX_ARTICLES_PER_CATEGORY`` after this method returns, so
            returning more is safe.
        """
        ...

    # ------------------------------------------------------------------
    # Shared helpers
    # ------------------------------------------------------------------

    def _make_article(
        self,
        title: str,
        url: str,
        content_snippet: str,
        source: str,
        category: str,
        image_url: str = "",
        published_at: str = "",
        raw_title: str = "",
        raw_content: str = "",
        content_hash: str = "",
        author: str = "",
    ) -> Article:
        """Build a fully standardised article dict including the category and image.

        New event-centric fields:
        - raw_title     : original headline before any normalization
        - raw_content   : full unmodified article body text
        - content_hash  : SHA-256 fingerprint for content-level dedup
        - author        : article author if available
        """
        return {
            "title":           title.strip(),
            "url":             url.strip(),
            "content_snippet": content_snippet.strip(),
            "source":          source.strip(),
            "category":        category.strip(),
            "image_url":       image_url.strip(),
            "published_at":    published_at.strip(),
            "raw_title":       raw_title.strip() if raw_title else title.strip(),
            "raw_content":     raw_content.strip() if raw_content else "",
            "content_hash":    content_hash.strip() if content_hash else "",
            "author":          author.strip() if author else "",
        }


# ---------------------------------------------------------------------------
# RSS Fetcher
# ---------------------------------------------------------------------------

class RSSFetcher(BaseNewsFetcher):
    """
    Category-aware RSS / Atom feed fetcher.

    For each category the fetcher scans all configured feed URLs and collects
    entries whose title or summary contains a category keyword.

    Parameters
    ----------
    feed_urls : list[str]
        One or more RSS / Atom feed URLs to parse.
    categories : list[str]
        The categories to collect articles for.

    Example
    -------
    >>> from config import CATEGORIES
    >>> fetcher = RSSFetcher(
    ...     feed_urls=["https://feeds.bbci.co.uk/news/rss.xml"],
    ...     categories=CATEGORIES,
    ... )
    >>> articles = fetcher.fetch()
    """

    def __init__(self, feed_urls: list[str], categories: list[str]) -> None:
        super().__init__(categories)
        if not feed_urls:
            raise ValueError("RSSFetcher requires at least one feed URL.")
        self._feed_urls = feed_urls
        # Pre-parse every feed once and cache the results so we don't
        # re-download the same feed for every category.
        self._feed_cache: dict[str, feedparser.FeedParserDict] = {}

    # ------------------------------------------------------------------
    # Parallel prefetch override
    # ------------------------------------------------------------------

    def _prefetch(self) -> None:
        """Download all RSS feed URLs concurrently into ``self._feed_cache``.

        Uses a ``ThreadPoolExecutor`` with ``RSS_PREFETCH_WORKERS`` threads.
        Each thread fetches exactly one feed URL; results are stored in the
        same ``_feed_cache`` dict that ``_get_parsed_feed`` checks, so all
        subsequent ``fetch_for_category`` calls are instant in-memory hits.

        Called once automatically at the start of :meth:`fetch`.
        """
        uncached = [u for u in self._feed_urls if u not in self._feed_cache]
        if not uncached:
            return

        logger.info(
            "  [RSSFetcher] Pre-fetching %d feed(s) with %d parallel workers…",
            len(uncached),
            RSS_PREFETCH_WORKERS,
        )

        def _download(url: str) -> tuple[str, feedparser.FeedParserDict | None]:
            logger.info("  [RSSFetcher] Downloading feed: %s", url)
            try:
                parsed = feedparser.parse(url)
                status = getattr(parsed, "status", 200)
                if status >= 400:
                    raise RuntimeError(f"HTTP {status} from feed: {url}")
                return url, parsed
            except Exception as exc:
                logger.warning(
                    "  [RSSFetcher] Failed to download feed %s — skipping. Error: %s",
                    url,
                    exc,
                )
                return url, None

        with concurrent.futures.ThreadPoolExecutor(max_workers=RSS_PREFETCH_WORKERS) as pool:
            for feed_url, parsed in pool.map(_download, uncached):
                if parsed is not None:
                    self._feed_cache[feed_url] = parsed

        logger.info(
            "  [RSSFetcher] Pre-fetch complete: %d/%d feed(s) ready.",
            len(self._feed_cache),
            len(self._feed_urls),
        )

    # ------------------------------------------------------------------
    # BaseNewsFetcher interface
    # ------------------------------------------------------------------

    def fetch_for_category(self, category: str) -> list[Article]:
        """
        Search all cached RSS feeds for entries matching ``category``.

        All feeds are already pre-loaded into ``_feed_cache`` by
        :meth:`_prefetch`, so every call to :meth:`_get_parsed_feed` here
        is an instant in-memory hit — no network I/O.

        Per-source cap (MAX_ARTICLES_PER_SOURCE_PER_CATEGORY) is applied
        per feed URL so no single feed dominates the category budget.
        """
        matched: list[Article] = []
        max_for_cat = get_max_articles_for_category(category)
        max_per_src = get_max_articles_per_source_for_category(category)

        for url in self._feed_urls:
            parsed = self._get_parsed_feed(url)
            if parsed is None:
                continue

            raw_source_name: str = parsed.feed.get("title", url)
            source_name: str = clean_source_name(raw_source_name, feed_url=url)
            source_count: int = 0  # articles taken from this specific feed

            for entry in _sort_entries_by_date(parsed.entries):
                # Stop once this feed has given its per-source quota.
                if source_count >= max_per_src:
                    break

                title   = entry.get("title", "").strip()
                link    = entry.get("link", "").strip()
                snippet = (
                    entry.get("summary")
                    or entry.get("description")
                    or entry.get("content", [{}])[0].get("value", "")
                    or ""
                ).strip()

                # Filter: only accept entries that match this category.
                if not _matches_category(f"{title} {snippet}", category, source_or_url=f"{url} {source_name}"):
                    continue

                # Extract image from RSS feed first (fast, no extra network call)
                image_url = extract_image_from_rss_entry(entry) or ""
                
                # Extract published_at from RSS feed
                published_at = ""
                import time
                if entry.get("published_parsed"):
                    published_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", entry.published_parsed)
                elif entry.get("updated_parsed"):
                    published_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", entry.updated_parsed)

                # Freshness gate: skip entries older than MAX_ARTICLE_AGE_HOURS
                # to avoid sending stale content to the expensive body-fetch + LLM.
                if _entry_too_old(entry, MAX_ARTICLE_AGE_HOURS):
                    continue

                # Attempt to fetch and extract the full cleaned article body.
                cleaned = None
                raw_body = None
                try:
                    cleaned, raw_body = extract_clean_body_with_raw(link)
                except Exception:
                    cleaned = None
                    raw_body = None

                content_to_use = cleaned if cleaned else snippet

                # Compute content hash for fingerprint dedup
                c_hash = ""
                if raw_body:
                    c_hash = compute_content_hash(raw_body)
                elif content_to_use:
                    c_hash = compute_content_hash(content_to_use)

                # Extract author from RSS entry
                author = ""
                if entry.get("author"):
                    author = entry.get("author", "")
                elif entry.get("authors"):
                    authors = entry.get("authors", [])
                    if authors and isinstance(authors[0], dict):
                        author = authors[0].get("name", "")
                    elif authors:
                        author = str(authors[0])

                # If no RSS image or date found, try extracting from the article page
                if (not image_url or not published_at) and cleaned:
                    try:
                        metadata = extract_metadata_from_url(link)
                        image_url = image_url or metadata.get("image_url", "")
                        published_at = published_at or metadata.get("published_at", "")
                    except Exception:
                        pass

                matched.append(
                    self._make_article(
                        title=title,
                        url=link,
                        content_snippet=content_to_use,
                        source=source_name,
                        category=category,
                        image_url=image_url,
                        published_at=published_at,
                        raw_title=title,
                        raw_content=raw_body or "",
                        content_hash=c_hash,
                        author=author,
                    )
                )
                source_count += 1

                # Early exit once the overall category budget is reached.
                if len(matched) >= max_for_cat:
                    return matched

        return matched

    # ------------------------------------------------------------------
    # Private helpers
    # ------------------------------------------------------------------

    def _get_parsed_feed(self, url: str) -> feedparser.FeedParserDict | None:
        """
        Return a parsed feedparser object from the in-memory cache.

        After :meth:`_prefetch` runs, every URL will already be in
        ``_feed_cache`` and this method never issues a network request.
        It retains a fallback download path for any URLs that were missed
        (e.g. if called directly without :meth:`_prefetch`).
        """
        if url in self._feed_cache:
            return self._feed_cache[url]

        logger.info("  [RSSFetcher] Downloading feed: %s", url)
        try:
            parsed = feedparser.parse(url)
            status = getattr(parsed, "status", 200)
            if status >= 400:
                raise RuntimeError(f"HTTP {status} from feed: {url}")
            self._feed_cache[url] = parsed
            return parsed
        except Exception as exc:
            logger.warning(
                "  [RSSFetcher] Failed to download feed %s — skipping. Error: %s",
                url,
                exc,
            )
            return None


# ---------------------------------------------------------------------------
# Maharashtra Marathi RSS Fetcher
# ---------------------------------------------------------------------------

class MaharashtraRSSFetcher:
    """
    Dedicated news fetcher for Maharashtra news published in the Marathi language.

    Fetches from premier Marathi news RSS feeds (ABP Majha, TV9 Marathi,
    Saam TV, Lokmat, Pudhari, Google News Marathi), verifies that the
    language is strictly Marathi using ``language_detector.is_marathi()``,
    and returns at least 10 high-quality articles per fetch cycle.
    """

    def __init__(self, feed_urls: list[str]) -> None:
        if not feed_urls:
            raise ValueError("MaharashtraRSSFetcher requires at least one feed URL.")
        self._feed_urls = feed_urls
        self._feed_cache: dict[str, feedparser.FeedParserDict] = {}

    def _prefetch(self) -> None:
        """Download all RSS feeds concurrently into cache."""
        uncached = [u for u in self._feed_urls if u not in self._feed_cache]
        if not uncached:
            return

        logger.info(
            "  [MaharashtraRSSFetcher] Pre-fetching %d Marathi feed(s) with %d workers…",
            len(uncached),
            RSS_PREFETCH_WORKERS,
        )

        def _download(url: str) -> tuple[str, feedparser.FeedParserDict | None]:
            try:
                parsed = feedparser.parse(url)
                status = getattr(parsed, "status", 200)
                if status >= 400:
                    raise RuntimeError(f"HTTP {status} from feed: {url}")
                return url, parsed
            except Exception as exc:
                logger.warning(
                    "  [MaharashtraRSSFetcher] Failed to download %s — skipping. Error: %s",
                    url,
                    exc,
                )
                return url, None

        with concurrent.futures.ThreadPoolExecutor(max_workers=RSS_PREFETCH_WORKERS) as pool:
            for feed_url, parsed in pool.map(_download, uncached):
                if parsed is not None:
                    self._feed_cache[feed_url] = parsed

    def fetch(self) -> list[Article]:
        """
        Fetch and return at least MIN_MAHARASHTRA_ARTICLES_PER_FETCH (10) articles
        in Marathi from Maharashtra.
        """
        self._prefetch()

        from language_detector import is_marathi
        from config import (
            MIN_MAHARASHTRA_ARTICLES_PER_FETCH,
            MAX_MAHARASHTRA_ARTICLES_PER_FETCH,
            MAX_MAHARASHTRA_ARTICLES_PER_SOURCE,
        )

        matched: list[Article] = []
        source_counts: dict[str, int] = {}
        seen_urls: set[str] = set()

        # Pass 1: Collect up to MAX_MAHARASHTRA_ARTICLES_PER_SOURCE per feed
        for url in self._feed_urls:
            parsed = self._feed_cache.get(url)
            if parsed is None:
                continue

            raw_source_name = parsed.feed.get("title", url)
            source_name = clean_source_name(raw_source_name, feed_url=url)

            for entry in _sort_entries_by_date(parsed.entries):
                link = entry.get("link", "").strip()
                if not link or link in seen_urls:
                    continue

                title = entry.get("title", "").strip()
                snippet = (
                    entry.get("summary")
                    or entry.get("description")
                    or entry.get("content", [{}])[0].get("value", "")
                    or ""
                ).strip()

                if not title:
                    continue

                # STRICT Marathi language check
                text_to_check = f"{title}. {snippet}"
                if not is_marathi(text_to_check):
                    continue

                # Check per-source quota (unless total collected is still low)
                count = source_counts.get(source_name, 0)
                if count >= MAX_MAHARASHTRA_ARTICLES_PER_SOURCE and len(matched) >= MIN_MAHARASHTRA_ARTICLES_PER_FETCH:
                    continue

                # Extract image
                image_url = extract_image_from_rss_entry(entry) or ""

                # Extract publication date
                published_at = ""
                import time
                if entry.get("published_parsed"):
                    published_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", entry.published_parsed)
                elif entry.get("updated_parsed"):
                    published_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", entry.updated_parsed)

                # Freshness gate
                if _entry_too_old(entry, MAX_ARTICLE_AGE_HOURS):
                    continue

                content_to_use = snippet if snippet else title
                c_hash = compute_content_hash(f"{title} {content_to_use}")

                author = entry.get("author", "")

                matched.append({
                    "title":           title,
                    "url":             link,
                    "content_snippet": content_to_use,
                    "source":          source_name,
                    "category":        "Maharashtra",
                    "image_url":       image_url,
                    "published_at":    published_at,
                    "language":        "mr",
                    "raw_title":       title,
                    "raw_content":     content_to_use,
                    "content_hash":    c_hash,
                    "author":          author,
                })
                seen_urls.add(link)
                source_counts[source_name] = count + 1

                if len(matched) >= MAX_MAHARASHTRA_ARTICLES_PER_FETCH:
                    break

            if len(matched) >= MAX_MAHARASHTRA_ARTICLES_PER_FETCH:
                break

        # Pass 2: Fallback if under MIN_MAHARASHTRA_ARTICLES_PER_FETCH (10), relax per-source limit
        if len(matched) < MIN_MAHARASHTRA_ARTICLES_PER_FETCH:
            logger.info(
                "  [MaharashtraRSSFetcher] Under %d articles (%d found). Relaxing source caps…",
                MIN_MAHARASHTRA_ARTICLES_PER_FETCH,
                len(matched),
            )
            for url in self._feed_urls:
                if len(matched) >= MIN_MAHARASHTRA_ARTICLES_PER_FETCH:
                    break
                parsed = self._feed_cache.get(url)
                if parsed is None:
                    continue

                raw_source_name = parsed.feed.get("title", url)
                source_name = clean_source_name(raw_source_name, feed_url=url)

                for entry in _sort_entries_by_date(parsed.entries):
                    link = entry.get("link", "").strip()
                    if not link or link in seen_urls:
                        continue

                    title = entry.get("title", "").strip()
                    snippet = (
                        entry.get("summary")
                        or entry.get("description")
                        or entry.get("content", [{}])[0].get("value", "")
                        or ""
                    ).strip()

                    if not title or not is_marathi(f"{title}. {snippet}"):
                        continue

                    image_url = extract_image_from_rss_entry(entry) or ""
                    published_at = ""
                    import time
                    if entry.get("published_parsed"):
                        published_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", entry.published_parsed)

                    # Freshness gate
                    if _entry_too_old(entry, MAX_ARTICLE_AGE_HOURS):
                        continue

                    matched.append({
                        "title":           title,
                        "url":             link,
                        "content_snippet": snippet,
                        "source":          source_name,
                        "category":        "Maharashtra",
                        "image_url":       image_url,
                        "published_at":    published_at,
                        "language":        "mr",
                        "raw_title":       title,
                        "raw_content":     "",
                        "content_hash":    "",
                        "author":          "",
                    })
                    seen_urls.add(link)
                    source_counts[source_name] = source_counts.get(source_name, 0) + 1

                    if len(matched) >= MAX_MAHARASHTRA_ARTICLES_PER_FETCH:
                        break

        logger.info(
            "  [MaharashtraRSSFetcher] Successfully fetched %d Marathi article(s) across sources: %s",
            len(matched),
            list(source_counts.keys()),
        )
        return matched



# ---------------------------------------------------------------------------
# Hacker News API Fetcher
# ---------------------------------------------------------------------------

class NewsAPIFetcher(BaseNewsFetcher):
    """
    Category-aware Hacker News top-stories fetcher.

    Downloads a large pool of top-story IDs once, caches their detail
    payloads, then keyword-filters them per category.

    Parameters
    ----------
    categories : list[str]
        The categories to collect articles for.
    top_stories_url : str, optional
        Override the top-stories endpoint (useful for testing).
    item_url_template : str, optional
        Override the per-item endpoint template (must contain ``{item_id}``).

    Example
    -------
    >>> from config import CATEGORIES
    >>> fetcher = NewsAPIFetcher(categories=CATEGORIES)
    >>> articles = fetcher.fetch()
    """

    def __init__(
        self,
        categories: list[str],
        top_stories_url: str = HN_TOP_STORIES_URL,
        item_url_template: str = HN_ITEM_URL,
    ) -> None:
        super().__init__(categories)
        self._top_stories_url   = top_stories_url
        self._item_url_template = item_url_template
        # Cache story detail dicts keyed by item ID.
        self._story_cache: dict[int, dict] = {}
        # Flat list of pre-fetched story IDs (populated lazily on first use).
        self._story_ids: list[int] | None = None

    # ------------------------------------------------------------------
    # BaseNewsFetcher interface
    # ------------------------------------------------------------------

    def fetch_for_category(self, category: str) -> list[Article]:
        """
        Scan the cached HN story pool for stories matching ``category``.
        Stories are already ranked by HN's own top-story algorithm, so the
        first MAX_ARTICLES_PER_SOURCE_PER_CATEGORY matches are the best ones.
        """
        self._ensure_stories_loaded()

        max_per_src = get_max_articles_per_source_for_category(category)
        matched: list[Article] = []
        for story_id, data in self._story_cache.items():
            if len(matched) >= max_per_src:
                break

            title   = data.get("title", "").strip()
            link    = data.get("url", "").strip()
            snippet = (
                f"HN score: {data.get('score', 'N/A')} | "
                f"Comments: {data.get('descendants', 0)} | "
                f"Discussion: https://news.ycombinator.com/item?id={story_id}"
            )

            if not _matches_category(f"{title} {snippet}", category):
                continue

            cleaned = None
            raw_body = None
            image_url = ""
            published_at = ""
            
            # Extract published time from HN data
            if data.get("time"):
                import datetime
                published_at = datetime.datetime.fromtimestamp(data["time"], datetime.timezone.utc).isoformat()
                
            try:
                cleaned, raw_body = extract_clean_body_with_raw(link)
                # Extract image from the linked article page
                image_url = extract_image_from_url(link) or ""
            except Exception:
                cleaned = None
                raw_body = None
                image_url = ""

            # Compute content hash for fingerprint dedup
            c_hash = ""
            if raw_body:
                c_hash = compute_content_hash(raw_body)
            elif cleaned:
                c_hash = compute_content_hash(cleaned)

            # Extract author from HN data
            author = data.get("by", "")

            matched.append(
                self._make_article(
                    title=title,
                    url=link,
                    content_snippet=cleaned if cleaned else snippet,
                    source="Hacker News",
                    category=category,
                    image_url=image_url,
                    published_at=published_at,
                    raw_title=title,
                    raw_content=raw_body or "",
                    content_hash=c_hash,
                    author=author,
                )
            )

        return matched

    # ------------------------------------------------------------------
    # Private helpers
    # ------------------------------------------------------------------

    def _ensure_stories_loaded(self) -> None:
        """
        Download the top-story ID list and fetch each story's detail payload
        exactly once, storing results in ``self._story_cache``.

        Uses a ``ThreadPoolExecutor`` with ``HN_FETCH_WORKERS`` threads so
        all ``HN_CANDIDATE_POOL`` items are fetched in parallel — completing
        in ~2–3 s instead of the 30+ s required by sequential requests.
        """
        if self._story_cache:
            return  # already loaded

        logger.info(
            "  [NewsAPIFetcher] Fetching top %d HN stories "
            "(%d parallel workers)…",
            HN_CANDIDATE_POOL,
            HN_FETCH_WORKERS,
        )
        try:
            response = requests.get(self._top_stories_url, timeout=REQUEST_TIMEOUT)
            response.raise_for_status()
            all_ids: list[int] = response.json()
        except Exception as exc:
            logger.warning(
                "  [NewsAPIFetcher] Could not load story IDs — skipping HN source. "
                "Error: %s",
                exc,
            )
            return

        candidate_ids = all_ids[:HN_CANDIDATE_POOL]

        def _fetch_item(item_id: int) -> tuple[int, dict] | None:
            try:
                item_url = self._item_url_template.format(item_id=item_id)
                r = requests.get(item_url, timeout=REQUEST_TIMEOUT)
                r.raise_for_status()
                data: dict = r.json()
                if data.get("title") and data.get("url"):
                    return item_id, data
            except Exception:
                pass
            return None

        loaded = 0
        with concurrent.futures.ThreadPoolExecutor(max_workers=HN_FETCH_WORKERS) as pool:
            for result in pool.map(_fetch_item, candidate_ids):
                if result is not None:
                    item_id, data = result
                    self._story_cache[item_id] = data
                    loaded += 1

        logger.info(
            "  [NewsAPIFetcher] Story pool ready: %d/%d usable stories loaded.",
            loaded,
            HN_CANDIDATE_POOL,
        )

class WebScraperFetcher(BaseNewsFetcher):
    """
    Scrapes Indian news landing pages for article links, then extracts the
    full article body with trafilatura + LexRank (via ``extract_clean_body``).

    Token-efficiency design
    ~~~~~~~~~~~~~~~~~~~~~~~
    ``extract_clean_body`` is expensive (HTTP download + NLP summarisation).
    To avoid calling it on URLs that will be discarded anyway, the fetcher
    uses a **two-phase filter**:

    Phase 1 — cheap, zero-network:
        Filter candidate URLs by anchor-text title alone using keyword
        matching.  Only candidates whose anchor text matches the target
        category proceed to Phase 2.  This discards the majority of links
        without making any additional HTTP requests.

    Phase 2 — expensive, only for survivors:
        Call ``extract_clean_body(url)`` on the small set of candidates that
        passed Phase 1.  Apply the category filter again on the richer
        title + body text to catch any false positives from Phase 1.

    Landing-page HTML cache
    ~~~~~~~~~~~~~~~~~~~~~~~
    Each landing page is fetched and parsed with BeautifulSoup exactly once
    per pipeline run, regardless of how many categories are being collected.
    The parsed soup is stored in ``self._page_cache`` and reused across all
    ``fetch_for_category`` calls, eliminating duplicate HTTP requests.

    Parameters
    ----------
    landing_urls : list[str]
        List of landing / section pages to scan for article links.
    categories : list[str]
        Categories to tag discovered articles with.
    """

    def __init__(self, landing_urls: list[str], categories: list[str]) -> None:
        super().__init__(categories)
        if not landing_urls:
            raise ValueError("WebScraperFetcher requires at least one landing URL.")
        self._landing_urls = landing_urls
        # Cache: landing_url → list of (absolute_url, anchor_text) tuples.
        # Populated once on first use (or during _prefetch); reused for every
        # category thereafter.
        self._page_cache: dict[str, list[tuple[str, str]]] = {}
        
        # Cache: absolute_url → (cleaned, raw_body, image_url, published_at)
        # Prevents redundant HTTP fetches for short anchor links across 50 categories.
        self._article_cache: dict[str, tuple[str, str, str, str]] = {}

    # ------------------------------------------------------------------
    # Parallel prefetch override
    # ------------------------------------------------------------------

    def _prefetch(self) -> None:
        """Download all landing pages concurrently into ``self._page_cache``.

        Uses a ``ThreadPoolExecutor`` with ``WEB_PREFETCH_WORKERS`` threads.
        Each thread fetches one landing page and parses its article links.
        Results are stored in ``_page_cache`` so all subsequent
        ``fetch_for_category`` calls are costless cache hits.

        Called once automatically at the start of :meth:`fetch`.
        """
        uncached = [u for u in self._landing_urls if u not in self._page_cache]
        if not uncached:
            return

        logger.info(
            "  [WebScraperFetcher] Pre-fetching %d landing page(s) with %d parallel workers…",
            len(uncached),
            WEB_PREFETCH_WORKERS,
        )

        with concurrent.futures.ThreadPoolExecutor(max_workers=WEB_PREFETCH_WORKERS) as pool:
            # _get_candidates already writes results into self._page_cache
            list(pool.map(self._get_candidates, uncached))

        logger.info(
            "  [WebScraperFetcher] Pre-fetch complete: %d/%d landing page(s) ready.",
            len(self._page_cache),
            len(self._landing_urls),
        )

    # ------------------------------------------------------------------
    # BaseNewsFetcher interface
    # ------------------------------------------------------------------

    def fetch_for_category(self, category: str) -> list[Article]:
        found: list[Article] = []
        max_for_cat = get_max_articles_for_category(category)
        max_per_src = get_max_articles_per_source_for_category(category)

        for landing in self._landing_urls:
            # ── Ensure landing page candidates are loaded (cached) ─────────
            candidates = self._get_candidates(landing)
            if not candidates:
                continue

            src_count = 0  # articles taken from this landing page this call

            for url, anchor_text in candidates:
                # ── Budget guards ──────────────────────────────────────────
                if len(found) >= max_for_cat:
                    break
                if src_count >= max_per_src:
                    break

                # ── PHASE 1: cheap title-only filter (no network) ──────────
                # Skip the expensive body fetch entirely when the anchor text
                # is long enough to be meaningful AND does not match.
                # Short / empty anchor text (e.g. icon-only links) is allowed
                # through so Phase 2 can inspect the actual body.
                if len(anchor_text) > 15 and not _matches_category(anchor_text, category):
                    continue

                # ── PHASE 2: fetch body only for surviving candidates ───────
                cleaned = None
                raw_body = None
                image_url = ""
                published_at = ""
                
                if url in self._article_cache:
                    cleaned, raw_body, image_url, published_at = self._article_cache[url]
                else:
                    try:
                        cleaned, raw_body = extract_clean_body_with_raw(url)
                        # Extract image and date from the article page
                        metadata = extract_metadata_from_url(url)
                        image_url = metadata.get("image_url", "")
                        published_at = metadata.get("published_at", "")
                    except Exception:
                        cleaned = None
                        raw_body = None
                        image_url = ""
                        published_at = ""
                    
                    self._article_cache[url] = (cleaned or "", raw_body or "", image_url, published_at)

                # Prefer anchor text as title; fall back to first body line.
                title   = anchor_text or (cleaned.splitlines()[0] if cleaned else "")
                snippet = cleaned or ""

                # Compute content hash for fingerprint dedup
                c_hash = ""
                if raw_body:
                    c_hash = compute_content_hash(raw_body)
                elif snippet:
                    c_hash = compute_content_hash(snippet)

                # Final category gate on the richer title + full body text.
                if not _matches_category(f"{title} {snippet}", category):
                    continue

                found.append(
                    self._make_article(
                        title=title or url,
                        url=url,
                        content_snippet=snippet,
                        source=clean_source_name(landing),
                        category=category,
                        image_url=image_url,
                        published_at=published_at,
                        raw_title=anchor_text or title or url,
                        raw_content=raw_body or "",
                        content_hash=c_hash,
                    )
                )
                src_count += 1

        return found

    # ------------------------------------------------------------------
    # Private helpers
    # ------------------------------------------------------------------

    def _get_candidates(self, landing: str) -> list[tuple[str, str]]:
        """
        Return the de-duplicated list of (absolute_url, anchor_text) pairs
        found on ``landing``.

        Results are cached in ``self._page_cache`` so the page is only
        downloaded and parsed once per run, even when ``fetch_for_category``
        is called 12+ times (once per category).
        """
        if landing in self._page_cache:
            return self._page_cache[landing]

        logger.info("  [WebScraperFetcher] Fetching landing page: %s", landing)
        try:
            r = requests.get(landing, timeout=REQUEST_TIMEOUT,
                             headers={"User-Agent": "Mozilla/5.0 (compatible; NewsCuratorBot/1.0)"})
            r.raise_for_status()
            soup = BeautifulSoup(r.text, "html.parser")
        except Exception as exc:
            logger.warning("  [WebScraperFetcher] Failed to fetch %s: %s", landing, exc)
            self._page_cache[landing] = []
            return []

        seen_urls: set[str] = set()
        candidates: list[tuple[str, str]] = []

        for a in soup.find_all("a", href=True):
            href = a.get("href", "")
            if not href or href.startswith("#") or href.startswith("mailto:"):
                continue

            full_url   = requests.compat.urljoin(landing, href)
            anchor_text = " ".join((a.get_text() or "").split())  # normalise whitespace

            import urllib.parse
            parsed = urllib.parse.urlparse(full_url)
            segments = [s for s in parsed.path.split('/') if s]
            last_segment = segments[-1] if segments else ""

            # URL heuristic: must look like a dated article path or have a long slug.
            url_looks_like_article = (
                "/20" in full_url
                or full_url.endswith(".html")
                or full_url.endswith(".ece")
                or full_url.endswith(".cms")
                or "-in-" in last_segment
                or "-to-" in last_segment
                or len(last_segment) > 25
            )
            if not url_looks_like_article:
                continue

            # Deduplicate on URL.
            if full_url in seen_urls:
                continue
            seen_urls.add(full_url)

            candidates.append((full_url, anchor_text))

        logger.info(
            "  [WebScraperFetcher] %d unique candidate URLs found on %s",
            len(candidates),
            landing,
        )
        self._page_cache[landing] = candidates
        return candidates
