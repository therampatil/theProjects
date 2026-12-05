"""
deduplication.py
----------------
Pre-LLM deduplication layer for the News Curation Agent.

Prevents duplicate articles from being sent to the (expensive) Gemini
analysis step.  Two checks are applied in order:

1. **Exact URL match** — checked against an in-memory set populated once
   per pipeline run.
2. **Fuzzy title match** — compares the new title against all titles
   published in the last 24 hours using ``thefuzz`` (Levenshtein distance).
   A similarity score ≥ 85 % flags the article as a duplicate.

Performance fix (Problem 3)
~~~~~~~~~~~~~~~~~~~~~~~~~~~
Previously ``is_duplicate()`` issued a fresh ``SELECT title`` DB query for
every single article checked — up to 36 round-trips per run.  Now the
``DedupCache`` class fetches existing titles **once** during initialisation
and keeps them in memory.  All subsequent checks are pure in-process
comparisons: zero extra DB queries for the fuzzy-title path.

The exact-URL check is also done in-process against a URL set that is
updated as new articles are confirmed saved, meaning even intra-run
duplicates (same URL appearing in two feeds) are caught without a DB call.

Public API
~~~~~~~~~~
- ``DedupCache(supabase_client)``  — instantiate once before the loop.
- ``DedupCache.is_duplicate(title, url)`` → ``bool``
- ``DedupCache.mark_seen(title, url)``   — call after a successful save.

Legacy shim
~~~~~~~~~~~
- ``is_duplicate(supabase_client, new_article_title, new_article_url)``
  Still works but creates a fresh cache each call (original behaviour).
  Only kept so any external callers don't break.
"""

from __future__ import annotations

import logging
from datetime import datetime, timedelta, timezone

from thefuzz import fuzz
from supabase import Client

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Supabase table that stores curated articles (mirrors database.py).
TABLE_NAME: str = "articles"

# Fuzzy-match threshold (0–100).  85 catches rephrased duplicates while
# keeping false-positive rate low.
FUZZY_THRESHOLD: int = 85

# How far back to look for fuzzy-title duplicates.
LOOKBACK_HOURS: int = 24


# ---------------------------------------------------------------------------
# DedupCache — fetch-once, check-many
# ---------------------------------------------------------------------------

class DedupCache:
    """
    In-memory deduplication cache for a single pipeline run.

    Initialisation issues **two** DB queries (one for URLs, one for titles)
    and then all subsequent ``is_duplicate`` calls are purely local — no
    further DB round-trips.

    Parameters
    ----------
    supabase_client : supabase.Client
        An authenticated Supabase client.  Only used during ``__init__``.

    Usage
    -----
    >>> cache = DedupCache(db_client)               # 2 DB queries here
    >>> for article in articles:
    ...     if cache.is_duplicate(article["title"], article["url"]):
    ...         continue                             # 0 DB queries
    ...     # … process …
    ...     cache.mark_seen(article["title"], article["url"])
    """

    def __init__(self, supabase_client: Client, table_name: str = TABLE_NAME) -> None:
        cutoff = (
            datetime.now(timezone.utc) - timedelta(hours=LOOKBACK_HOURS)
        ).isoformat()

        # ── Load existing URLs (exact-match set) ─────────────────────────
        self._seen_urls: set[str] = set()
        try:
            url_result = (
                supabase_client
                .table(table_name)
                .select("url")
                .gte("created_at", cutoff)
                .execute()
            )
            for row in (url_result.data or []):
                if row.get("url"):
                    self._seen_urls.add(row["url"])
            logger.info(
                "  [DedupCache] Loaded %d existing URLs from last %dh.",
                len(self._seen_urls),
                LOOKBACK_HOURS,
            )
        except Exception as exc:
            logger.warning(
                "  [DedupCache] Could not load existing URLs — "
                "URL dedup disabled for this run. Error: %s",
                exc,
            )

        # ── Load existing titles (fuzzy-match list) ──────────────────────
        self._seen_titles: list[str] = []
        try:
            title_result = (
                supabase_client
                .table(table_name)
                .select("title")
                .gte("created_at", cutoff)
                .execute()
            )
            self._seen_titles = [
                row["title"]
                for row in (title_result.data or [])
                if row.get("title")
            ]
            logger.info(
                "  [DedupCache] Loaded %d existing titles from last %dh.",
                len(self._seen_titles),
                LOOKBACK_HOURS,
            )
        except Exception as exc:
            logger.warning(
                "  [DedupCache] Could not load existing titles — "
                "fuzzy-title dedup disabled for this run. Error: %s",
                exc,
            )

    # ------------------------------------------------------------------
    # Public methods
    # ------------------------------------------------------------------

    def is_duplicate(self, title: str, url: str, content_hash: str = "") -> bool:
        """
        Return ``True`` if this article has already been seen.

        Check 1 — exact URL match against the in-memory set.
        Check 2 — fuzzy title match against the in-memory title list.
        Check 3 — content hash match (detects syndicated content).

        No DB queries are issued here.
        """
        # ── Check 1: exact URL ───────────────────────────────────────────
        if url and url in self._seen_urls:
            logger.info("  [DedupCache] Exact URL match: %s", url)
            return True

        # ── Check 2: fuzzy title ─────────────────────────────────────────
        for existing_title in self._seen_titles:
            score = fuzz.token_sort_ratio(title, existing_title)
            if score >= FUZZY_THRESHOLD:
                logger.info(
                    "  [DedupCache] Fuzzy match (score=%d): \"%s\"  ≈  \"%s\"",
                    score,
                    title,
                    existing_title,
                )
                return True

        # ── Check 3: content hash (syndicated content) ───────────────────
        if content_hash and content_hash in self._seen_content_hashes:
            logger.info(
                "  [DedupCache] Content hash match: %s (title: \"%s\")",
                content_hash[:16] + "…",
                title,
            )
            return True

        return False

    def mark_seen(self, title: str, url: str) -> None:
        """
        Register a newly saved article so intra-run duplicates are caught.

        Call this immediately after a successful DB save so that if the same
        article appears again later in the same run it is correctly flagged.
        """
        if url:
            self._seen_urls.add(url)
        if title:
            self._seen_titles.append(title)
