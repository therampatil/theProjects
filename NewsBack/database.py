"""
database.py
-----------
Database Module for the News Curation Agent.

Responsibilities
~~~~~~~~~~~~~~~~
- Initialise an authenticated Supabase client from environment credentials.
- Upsert a single processed article into the ``articles`` table,
  using ``url`` as the unique conflict key to prevent duplicate rows.

Expected Supabase table schemas (``articles`` & ``headlines``)
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Run the following SQL once in your Supabase SQL editor to create the tables:

    CREATE TABLE IF NOT EXISTS articles (
        id               BIGSERIAL PRIMARY KEY,
        title            TEXT          NOT NULL,
        url              TEXT          NOT NULL UNIQUE,   -- conflict target
        source           TEXT,
        category         TEXT,
        overview         TEXT,
        topic_of_news    TEXT,
        image_url        TEXT,                           -- featured image URL
        published_at     TIMESTAMPTZ,                    -- article publication date
        created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
        updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW()
    );

    CREATE TABLE IF NOT EXISTS headlines (
        id               BIGSERIAL PRIMARY KEY,
        title            TEXT          NOT NULL,
        url              TEXT          NOT NULL UNIQUE,   -- conflict target
        source           TEXT,
        category         TEXT,
        overview         TEXT,
        topic_of_news    TEXT,
        image_url        TEXT,                           -- featured image URL
        published_at     TIMESTAMPTZ,                    -- article publication date
        created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
        updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW()
    );

    -- Optional: auto-update the updated_at column on every row change.
    CREATE OR REPLACE FUNCTION update_articles_updated_at_column()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.updated_at = NOW();
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;

    CREATE OR REPLACE TRIGGER set_articles_updated_at
    BEFORE UPDATE ON articles
    FOR EACH ROW EXECUTE FUNCTION update_articles_updated_at_column();

    CREATE OR REPLACE FUNCTION update_headlines_updated_at_column()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.updated_at = NOW();
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;

    CREATE OR REPLACE TRIGGER set_headlines_updated_at
    BEFORE UPDATE ON headlines
    FOR EACH ROW EXECUTE FUNCTION update_headlines_updated_at_column();
"""


from __future__ import annotations

import logging
import os
from datetime import datetime, timedelta, timezone
from typing import Any

from supabase import Client, create_client

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Types
# ---------------------------------------------------------------------------

# Processed article dict produced by the AI processing layer.
ProcessedArticle = dict[str, str]

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Name of the Supabase table that stores curated news articles.
TABLE_NAME: str = "articles"

# Name of the Supabase table that stores curated Maharashtra news articles.
MAHARASHTRA_TABLE_NAME: str = "maharashtra_articles"

# Name of the Supabase table that stores curated Maharashtra headlines.
MAHARASHTRA_HEADLINES_TABLE_NAME: str = "maharashtra_headlines"

# Column used to detect duplicates. Must have a UNIQUE constraint in Postgres.
CONFLICT_COLUMN: str = "url"

# Columns written to the database.  Matches the table schema above.
DB_COLUMNS: tuple[str, ...] = (
    "title",
    "url",
    "source",
    "category",
    "overview",
    "topic_of_news",
    "image_url",
    "published_at",
    "is_breaking",    # True when 3+ different sources cover the same story
)

# Columns written to the maharashtra_articles table.
MAHARASHTRA_DB_COLUMNS: tuple[str, ...] = (
    "title",
    "url",
    "source",
    "category",
    "overview",
    "topic_of_news",
    "image_url",
    "published_at",
    "language",
    "is_breaking",
)

# Column used to force recency ordering.
# On every upsert we write the current UTC timestamp so newly saved (or
# re-processed) articles always sort to the top when the frontend queries
# ORDER BY created_at DESC.
CREATED_AT_COLUMN: str = "created_at"


# ---------------------------------------------------------------------------
# Client initialisation
# ---------------------------------------------------------------------------


def get_maharashtra_supabase_client() -> Client:
    """
    Read Supabase credentials for Maharashtra news from the environment.

    If ``MAHARASHTRA_SUPABASE_URL`` and ``MAHARASHTRA_SUPABASE_KEY`` are set,
    connects to that separate database. Otherwise, falls back to the default
    ``SUPABASE_URL`` and ``SUPABASE_KEY`` client.

    Returns
    -------
    supabase.Client
        An authenticated Supabase client for Maharashtra news.
    """
    url = os.getenv("MAHARASHTRA_SUPABASE_URL", "").strip()
    key = os.getenv("MAHARASHTRA_SUPABASE_KEY", "").strip()

    if url and key:
        client: Client = create_client(url, key)
        logger.info("[Database] Dedicated Maharashtra Supabase client initialised.")
        return client

    # Fall back to primary Supabase client
    return get_supabase_client()


def get_supabase_client() -> Client:
    """
    Read Supabase credentials from the environment and return a live client.

    Both ``SUPABASE_URL`` and ``SUPABASE_KEY`` must be present in the
    environment (loaded from ``.env`` via ``python-dotenv`` before this
    function is called).

    Returns
    -------
    supabase.Client
        An authenticated, ready-to-use Supabase client.

    Raises
    ------
    EnvironmentError
        If either ``SUPABASE_URL`` or ``SUPABASE_KEY`` is missing or empty.
    """
    url = os.getenv("SUPABASE_URL", "").strip()
    key = os.getenv("SUPABASE_KEY", "").strip()

    missing = [name for name, val in (("SUPABASE_URL", url), ("SUPABASE_KEY", key)) if not val]
    if missing:
        raise EnvironmentError(
            f"The following Supabase environment variable(s) are not set: "
            f"{', '.join(missing)}. "
            f"Add them to your .env file and ensure load_dotenv() is called first."
        )

    client: Client = create_client(url, key)
    logger.info("[Database] Supabase client initialised successfully.")
    return client


# ---------------------------------------------------------------------------
# Upsert function
# ---------------------------------------------------------------------------


def save_article(client: Client, article: ProcessedArticle) -> bool:
    """
    Upsert a single processed article into the ``articles`` table.

    Uses Supabase's ``upsert`` with ``on_conflict="url"`` so that:
    - If no row with that URL exists → a new row is inserted.
    - If a row with that URL already exists → the existing row is updated
      with the latest LLM analysis (idempotent re-runs are safe).

    Parameters
    ----------
    client : supabase.Client
        The authenticated Supabase client from :func:`get_supabase_client`.
    article : ProcessedArticle
        A dict containing at minimum the keys defined in :data:`DB_COLUMNS`.

    Returns
    -------
    bool
        ``True`` if the upsert succeeded, ``False`` if it failed (the error
        is logged so the caller can continue with the next article).
    """
    title = article.get("title", "Unknown")

    # Build the payload from only the columns we want to write.
    # Extra keys that exist in the article dict (e.g. debug fields) are
    # deliberately excluded to avoid Supabase schema mismatch errors.
    payload: dict[str, Any] = {}
    for col in DB_COLUMNS:
        val = article.get(col, "")
        if col == "published_at" and val == "":
            payload[col] = None
        else:
            payload[col] = val

    # NOTE: created_at is intentionally NOT set here.
    # On INSERT, Postgres uses DEFAULT NOW() from the schema.
    # On upsert conflict (same URL), we leave created_at unchanged so the
    # article keeps its original publication timestamp and doesn't jump to
    # the top of the feed incorrectly.

    try:
        response = (
            client.table(TABLE_NAME)
            .upsert(payload, on_conflict=CONFLICT_COLUMN)
            .execute()
        )

        # The Supabase Python client raises an exception on HTTP errors, but
        # check the data field as an extra guard for unexpected empty results.
        if not response.data:
            logger.warning(
                "  [Database] Upsert for \"%s\" returned no data — "
                "the row may not have been written.",
                title,
            )
            return False

        logger.info("  [Database] Saved: \"%s\"", title)
        return True

    except Exception as exc:
        # Catch-all: network errors, auth failures, schema mismatches, etc.
        # We log the full error and return False so the loop can continue.
        logger.error(
            "  [Database] Failed to save \"%s\" — skipping. Error: %s",
            title,
            exc,
        )
        return False


# ---------------------------------------------------------------------------
# Batch upsert function
# ---------------------------------------------------------------------------


def save_articles_batch(client: Client, articles: list[ProcessedArticle]) -> tuple[int, int]:
    """
    Upsert a list of processed articles into the ``articles`` table in a
    single HTTP round-trip.

    Builds one payload list from all articles and calls Supabase ``upsert``
    once.  This replaces N sequential ``save_article`` calls with a single
    batch request, dramatically reducing network overhead when saving many
    articles.

    Parameters
    ----------
    client : supabase.Client
        The authenticated Supabase client from :func:`get_supabase_client`.
    articles : list[ProcessedArticle]
        List of enriched article dicts, each containing at minimum the keys
        defined in :data:`DB_COLUMNS`.

    Returns
    -------
    tuple[int, int]
        ``(saved_count, failed_count)`` — the number of articles successfully
        upserted and the number that failed (0 on full success, len(articles)
        on a total failure).
    """
    if not articles:
        return 0, 0

    payloads: list[dict[str, Any]] = []
    for article in articles:
        payload: dict[str, Any] = {}
        for col in DB_COLUMNS:
            val = article.get(col, "")
            if col == "published_at" and val == "":
                payload[col] = None
            else:
                payload[col] = val
        # created_at intentionally omitted — Postgres DEFAULT handles INSERT;
        # upsert conflict leaves the original timestamp unchanged.
        payloads.append(payload)

    try:
        response = (
            client.table(TABLE_NAME)
            .upsert(payloads, on_conflict=CONFLICT_COLUMN)
            .execute()
        )

        if not response.data:
            logger.warning(
                "  [Database] Batch upsert of %d article(s) returned no data — "
                "rows may not have been written.",
                len(payloads),
            )
            return 0, len(articles)

        saved = len(response.data)
        logger.info(
            "  [Database] Batch saved %d/%d article(s).",
            saved,
            len(articles),
        )
        return saved, len(articles) - saved

    except Exception as exc:
        logger.error(
            "  [Database] Batch upsert failed for %d article(s) — skipping batch. Error: %s",
            len(payloads),
            exc,
        )
        return 0, len(articles)


# ---------------------------------------------------------------------------
# Maharashtra articles batch upsert functions
# ---------------------------------------------------------------------------


def save_maharashtra_article(client: Client, article: ProcessedArticle) -> bool:
    """
    Upsert a single processed Maharashtra article into the ``maharashtra_articles`` table.

    Uses Supabase's ``upsert`` with ``on_conflict="url"``.
    """
    title = article.get("title", "Unknown")
    payload: dict[str, Any] = {}
    for col in MAHARASHTRA_DB_COLUMNS:
        val = article.get(col, "")
        if col == "published_at" and val == "":
            payload[col] = None
        elif col == "language" and not val:
            payload[col] = "mr"
        elif col == "category" and not val:
            payload[col] = "Maharashtra"
        else:
            payload[col] = val

    try:
        response = (
            client.table(MAHARASHTRA_TABLE_NAME)
            .upsert(payload, on_conflict=CONFLICT_COLUMN)
            .execute()
        )
        if not response.data:
            logger.warning(
                "  [Database] Upsert for Maharashtra article \"%s\" returned no data.",
                title,
            )
            return False

        logger.info("  [Database] Saved Maharashtra article: \"%s\"", title)
        return True

    except Exception as exc:
        logger.error(
            "  [Database] Failed to save Maharashtra article \"%s\" — skipping. Error: %s",
            title,
            exc,
        )
        return False


def save_maharashtra_articles_batch(client: Client, articles: list[ProcessedArticle]) -> tuple[int, int]:
    """
    Upsert a list of processed Maharashtra articles into the ``maharashtra_articles``
    table in a single HTTP round-trip.
    """
    if not articles:
        return 0, 0

    payloads: list[dict[str, Any]] = []
    for article in articles:
        payload: dict[str, Any] = {}
        for col in MAHARASHTRA_DB_COLUMNS:
            val = article.get(col, "")
            if col == "published_at" and val == "":
                payload[col] = None
            elif col == "language" and not val:
                payload[col] = "mr"
            elif col == "category" and not val:
                payload[col] = "Maharashtra"
            else:
                payload[col] = val
        payloads.append(payload)

    try:
        response = (
            client.table(MAHARASHTRA_TABLE_NAME)
            .upsert(payloads, on_conflict=CONFLICT_COLUMN)
            .execute()
        )

        if not response.data:
            logger.warning(
                "  [Database] Batch upsert of %d Maharashtra article(s) returned no data.",
                len(payloads),
            )
            return 0, len(articles)

        saved = len(response.data)
        logger.info(
            "  [Database] Batch saved %d/%d Maharashtra article(s).",
            saved,
            len(articles),
        )
        return saved, len(articles) - saved

    except Exception as exc:
        err_msg = str(exc)
        if "PGRST205" in err_msg or "schema cache" in err_msg or "maharashtra_articles" in err_msg:
            logger.error(
                "  [Database] Table 'maharashtra_articles' not found in Supabase! "
                "Please execute schema/maharashtra_articles.sql in your Supabase SQL Editor. Error: %s",
                exc,
            )
        else:
            logger.error(
                "  [Database] Batch upsert failed for %d Maharashtra article(s) — skipping batch. Error: %s",
                len(payloads),
                exc,
            )
        return 0, len(articles)



# ---------------------------------------------------------------------------
# Headlines batch upsert function
# ---------------------------------------------------------------------------


def save_headlines_batch(client: Client, headlines: list[dict[str, Any]]) -> tuple[int, int]:
    """
    Upsert a list of headlines into the ``headlines`` table in a single HTTP
    round-trip.

    Parameters
    ----------
    client : supabase.Client
        The authenticated Supabase client.
    headlines : list[dict]
        List of selected headline dicts, each containing at minimum the keys
        defined in :data:`DB_COLUMNS`.

    Returns
    -------
    tuple[int, int]
        ``(saved_count, failed_count)`` — the number of headlines successfully
        upserted and the number that failed.
    """
    if not headlines:
        return 0, 0

    payloads: list[dict[str, Any]] = []
    for hl in headlines:
        payload: dict[str, Any] = {}
        for col in DB_COLUMNS:
            val = hl.get(col, "")
            if col == "published_at" and val == "":
                payload[col] = None
            else:
                payload[col] = val
        # created_at intentionally omitted — Postgres DEFAULT handles INSERT.
        payloads.append(payload)

    try:
        response = (
            client.table("headlines")
            .upsert(payloads, on_conflict=CONFLICT_COLUMN)
            .execute()
        )

        if not response.data:
            logger.warning(
                "  [Database] Batch upsert of %d headline(s) returned no data.",
                len(payloads),
            )
            return 0, len(headlines)

        saved = len(response.data)
        logger.info(
            "  [Database] Batch saved %d/%d headline(s).",
            saved,
            len(headlines),
        )
        return saved, len(headlines) - saved

    except Exception as exc:
        logger.error(
            "  [Database] Batch upsert failed for %d headline(s). Error: %s",
            len(payloads),
            exc,
        )
        return 0, len(headlines)


def save_maharashtra_headlines_batch(
    client: Client,
    headlines: list[dict[str, Any]],
) -> tuple[int, int]:
    """
    Upsert a list of Maharashtra headlines into the ``maharashtra_headlines`` table
    in a single HTTP round-trip.

    Parameters
    ----------
    client : supabase.Client
        The authenticated Supabase client.
    headlines : list[dict]
        List of selected headline dicts, each containing keys defined in
        :data:`MAHARASHTRA_DB_COLUMNS`.

    Returns
    -------
    tuple[int, int]
        ``(saved_count, failed_count)``
    """
    if not headlines:
        return 0, 0

    now_iso = datetime.now(timezone.utc).isoformat()
    payloads: list[dict[str, Any]] = []
    for hl in headlines:
        payload: dict[str, Any] = {}
        for col in MAHARASHTRA_DB_COLUMNS:
            val = hl.get(col, "")
            if col == "published_at" and val == "":
                payload[col] = None
            else:
                payload[col] = val
        payload[CREATED_AT_COLUMN] = now_iso
        payloads.append(payload)

    try:
        response = (
            client.table(MAHARASHTRA_HEADLINES_TABLE_NAME)
            .upsert(payloads, on_conflict=CONFLICT_COLUMN)
            .execute()
        )

        if not response.data:
            logger.warning(
                "  [Database] Batch upsert of %d Maharashtra headline(s) returned no data.",
                len(payloads),
            )
            return 0, len(headlines)

        saved = len(response.data)
        logger.info(
            "  [Database] Batch saved %d/%d Maharashtra headline(s).",
            saved,
            len(headlines),
        )
        return saved, len(headlines) - saved

    except Exception as exc:
        logger.error(
            "  [Database] Batch upsert failed for %d Maharashtra headline(s). Error: %s",
            len(payloads),
            exc,
        )
        return 0, len(headlines)



# ---------------------------------------------------------------------------
# The Divide upsert function
# ---------------------------------------------------------------------------


def save_divide(client: Client, divide_data: dict[str, Any]) -> bool:
    """
    Upsert today's Divide debate topic into the ``the_divide`` table.

    Parameters
    ----------
    client : supabase.Client
        The authenticated Supabase client.
    divide_data : dict
        A dictionary containing the debate card fields.

    Returns
    -------
    bool
        True if the upsert succeeded, False otherwise.
    """
    from datetime import date
    today_str = date.today().isoformat()
    title = divide_data.get("title", "Unknown")

    payload = {
        "topic_date":         today_str,
        "title":              divide_data.get("title", ""),
        "description":        divide_data.get("description", ""),
        "tags":               divide_data.get("tags", []),
        "argument_for":       divide_data.get("argument_for", ""),
        "argument_against":   divide_data.get("argument_against", ""),
        "vote_for_count":     0,
        "vote_against_count": 0,
        "source_article_url": divide_data.get("source_article_url", ""),
        "category":           divide_data.get("category", ""),
        "image_url":          divide_data.get("image_url", ""),
    }

    try:
        response = (
            client.table("the_divide")
            .upsert(payload, on_conflict="topic_date")
            .execute()
        )
        if not response.data:
            logger.warning("  [Database] Upsert returned no data for Divide topic: %s", title)
            return False
        logger.info("  [Database] Saved today's Divide topic: %s", title)
        return True
    except Exception as exc:
        logger.error("  [Database] Failed to save Divide topic \"%s\". Error: %s", title, exc)
        return False


# ---------------------------------------------------------------------------
# Pipeline Run History
# ---------------------------------------------------------------------------


def save_pipeline_run(client: Client, run_data: dict[str, Any]) -> bool:
    """
    Insert a record into the ``pipeline_runs`` table at the end of each cycle.

    Parameters
    ----------
    client : supabase.Client
    run_data : dict
        Keys: started_at, finished_at, articles_fetched, articles_wrangled,
              articles_saved, articles_skipped, status, error_message,
              duration_seconds.
    """
    try:
        client.table("pipeline_runs").insert(run_data).execute()
        logger.info(
            "  [Database] Pipeline run recorded (saved=%d, duration=%.1fs).",
            run_data.get("articles_saved", 0),
            run_data.get("duration_seconds", 0.0),
        )
        return True
    except Exception as exc:
        logger.warning("  [Database] Could not save pipeline run record: %s", exc)
        return False


# ---------------------------------------------------------------------------
# Article TTL Cleanup
# ---------------------------------------------------------------------------


def cleanup_old_articles(client: Client, days: int = 30) -> int:
    """
    Delete articles (and headlines) older than ``days`` days.

    Returns the number of rows deleted from the articles table.
    Safe to run at any time — returns 0 if nothing is old enough to delete.
    """
    cutoff = (
        datetime.now(timezone.utc) - timedelta(days=days)
    ).isoformat()

    deleted = 0
    for table in ("articles", "headlines", "maharashtra_articles", "maharashtra_headlines"):
        try:
            resp = client.table(table).delete().lt("created_at", cutoff).execute()
            n = len(resp.data or [])
            deleted += n
            logger.info("  [Database] TTL cleanup: deleted %d old rows from '%s'.", n, table)
        except Exception as exc:
            logger.warning("  [Database] TTL cleanup failed for '%s': %s", table, exc)

    return deleted


# ---------------------------------------------------------------------------
# Trending Topics
# ---------------------------------------------------------------------------


def save_trending_topics(client: Client, topics: list[dict[str, Any]]) -> int:
    """
    Upsert today's trending topic records into the ``trending_topics`` table.

    Each record:
      { topic, article_count, categories, computed_at }

    Uses the ``topic`` field as the conflict key (UNIQUE constraint).
    Returns number of rows successfully saved.
    """
    if not topics:
        return 0

    now_iso = datetime.now(timezone.utc).isoformat()
    payloads = [
        {
            "topic":         t["topic"],
            "article_count": t["article_count"],
            "categories":    t.get("categories", []),
            "computed_at":   now_iso,
        }
        for t in topics
    ]

    try:
        resp = (
            client.table("trending_topics")
            .upsert(payloads, on_conflict="topic")
            .execute()
        )
        saved = len(resp.data or [])
        logger.info("  [Database] Saved %d trending topic(s).", saved)
        return saved
    except Exception as exc:
        logger.error("  [Database] Failed to save trending topics: %s", exc)
        return 0

