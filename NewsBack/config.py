"""
config.py
---------
Central configuration for the News Curation Agent.

All pipeline-wide constants live here so every module imports from one
place.  To change a category or limit, edit this file only.
"""

from __future__ import annotations

# ---------------------------------------------------------------------------
# News Categories
# ---------------------------------------------------------------------------

# The canonical list of categories the agent curates news for.
# Every article in the pipeline will be tagged with exactly one of these.
CATEGORIES: list[str] = [
    "Law",
    "Business",
    "Technology",
    "Money",
    "Society",
    "Global",
    "Environment",
    "Career",
    "Social",
    "Education"
]



# ---------------------------------------------------------------------------
# Fetching limits
# ---------------------------------------------------------------------------

MAX_ARTICLES_PER_CATEGORY: int = 3

# Minimum articles expected per category.  Fewer triggers a warning log.
MIN_ARTICLES_PER_CATEGORY: int = 1

# Per-source quota inside one category: no single feed / scraper can
# consume more than this fraction of the category budget.  This prevents
# one dominant source from filling all slots.
MAX_ARTICLES_PER_SOURCE_PER_CATEGORY: int = 3

# ── Technology Category Specific Limits ────────────────────────────────────
# Guaranteed volume and source diversity for technical news.
MIN_TECH_ARTICLES_PER_FETCH: int = 10
MAX_TECH_ARTICLES_PER_FETCH: int = 15
MAX_ARTICLES_PER_SOURCE_FOR_TECH: int = 2  # Max 2 per tech source ensures >= 5 diverse publishers


def get_max_articles_for_category(category: str) -> int:
    """Return max articles allowed for the given category."""
    if category and category.strip().lower() == "technology":
        return MAX_TECH_ARTICLES_PER_FETCH
    return MAX_ARTICLES_PER_CATEGORY


def get_min_articles_for_category(category: str) -> int:
    """Return min articles expected for the given category."""
    if category and category.strip().lower() == "technology":
        return MIN_TECH_ARTICLES_PER_FETCH
    return MIN_ARTICLES_PER_CATEGORY


def get_max_articles_per_source_for_category(category: str) -> int:
    """Return per-source article cap for the given category to guarantee source diversity."""
    if category and category.strip().lower() == "technology":
        return MAX_ARTICLES_PER_SOURCE_FOR_TECH
    return MAX_ARTICLES_PER_SOURCE_PER_CATEGORY

# Absolute ceiling on the total number of articles that enter the
# process-and-save loop across ALL categories.  Set to 0 to disable.
# Useful for keeping LLM costs predictable on a single run.
# e.g. 12 categories × 5 articles = 60 max; set lower to cap spending.
MAX_TOTAL_ARTICLES_PER_RUN: int = 120  # Max 10 per category across 12 categories

# Maximum age (in hours) of articles accepted from RSS feeds.
# Articles older than this are skipped during fetch to prioritise freshness.
# Set to 0 to disable age filtering.
MAX_ARTICLE_AGE_HOURS: int = 3


# ---------------------------------------------------------------------------
# Maharashtra News Configuration
# ---------------------------------------------------------------------------
# Dedicated table in Supabase for curated Maharashtra Marathi news articles.
MAHARASHTRA_TABLE_NAME: str = "maharashtra_articles"

# Dedicated table in Supabase for curated Maharashtra Marathi headlines.
MAHARASHTRA_HEADLINES_TABLE_NAME: str = "maharashtra_headlines"

# Number of Maharashtra headlines to extract per run
MAHARASHTRA_HEADLINES_PER_RUN: int = 10

# Minimum articles guaranteed per fetch run for Maharashtra news.
MIN_MAHARASHTRA_ARTICLES_PER_FETCH: int = 10

# Maximum articles kept per fetch run for Maharashtra news.
MAX_MAHARASHTRA_ARTICLES_PER_FETCH: int = 15

# Maximum articles allowed from a single Marathi source per run (preserves diversity)
MAX_MAHARASHTRA_ARTICLES_PER_SOURCE: int = 4

# Target language for Maharashtra news
MAHARASHTRA_TARGET_LANGUAGE: str = "mr"

# Premier Marathi news outlets
MAHARASHTRA_SOURCE_TIER_1: list[str] = [
    "abp majha",
    "tv9 marathi",
    "saam tv",
    "lokmat",
    "loksatta",
    "maharashtra times",
    "sakal",
    "pudhari",
]

MAHARASHTRA_SOURCE_TIER_2: list[str] = [
    "google news marathi",
]

# ---------------------------------------------------------------------------
# Article ranking / scoring  (Improvement 4)
# ---------------------------------------------------------------------------
# Before applying MAX_TOTAL_ARTICLES_PER_RUN, each article is given a cheap
# quality score so the *best* articles reach the LLM — not just the first
# ones fetched.  Scoring uses only signals already present in the article
# dict (no extra network calls).
#
# Score components (all normalised to 0-1 before weighting):
#   snippet_length   – longer snippets carry more information.
#   keyword_density  – fraction of category keywords found in title+snippet.
#   source_tier      – premier Indian outlets score higher.
#
# Tune the weights below to shift priority between components.
# They do NOT need to sum to 1; the raw weighted sum is used for ranking.

SCORE_WEIGHT_RECENCY:         float = 0.35  # freshness of the article
SCORE_WEIGHT_SNIPPET_LENGTH:  float = 0.25  # richness of content available
SCORE_WEIGHT_KEYWORD_DENSITY: float = 0.25  # how on-topic the article is
SCORE_WEIGHT_SOURCE_TIER:     float = 0.15  # editorial quality signal

# Source tiers for the source_tier score component.
# Tier 1 → 1.0,  Tier 2 → 0.6,  anything else → 0.2.
# Add / remove sources freely; matching is case-insensitive substring.
SOURCE_TIER_1: list[str] = [
    "tldr", "techcrunch", "the verge", "ars technica", "wired",
    "mit tech review", "technology review",
    "the hindu", "indian express", "mint", "livemint",
    "economic times", "business standard",
]
SOURCE_TIER_2: list[str] = [
    "engadget", "bleepingcomputer", "slashdot",
    "ndtv", "hindustan times", "india today",
    "times of india", "scroll", "wire",
]


# ---------------------------------------------------------------------------
# Concurrent fetching
# ---------------------------------------------------------------------------

# Max parallel threads used to pre-download all RSS feed URLs at the start
# of the pipeline.  Each thread issues one HTTP request; 10 is safe for
# typical CI/CD runners and home networks.
RSS_PREFETCH_WORKERS: int = 10

# Max parallel threads for pre-downloading web landing pages.
# Kept lower than RSS because landing pages are heavier HTML payloads.
WEB_PREFETCH_WORKERS: int = 6

# ---------------------------------------------------------------------------
# Batch database saves
# ---------------------------------------------------------------------------

# Number of successfully-analysed articles to accumulate before flushing
# them to Supabase in a single batch upsert.  Smaller values protect against
# data loss on crash; larger values reduce HTTP round-trips.
# Set to 0 to flush all at once at the very end of the run.
BATCH_SIZE: int = 10

# ---------------------------------------------------------------------------
# Pipeline timing
# ---------------------------------------------------------------------------

# Seconds to sleep between sequential article-process-save cycles.
# Keeps us within LLM and Supabase rate limits.
INTER_ARTICLE_SLEEP: float = 2.0

# ---------------------------------------------------------------------------
# AI retry / rate-limit handling
# ---------------------------------------------------------------------------

# Maximum number of times analyze_article() will retry a single article
# before giving up and returning None.
AI_MAX_RETRIES: int = 3

# Base back-off in seconds.  The actual wait time is:
#   base * (2 ** attempt)  →  2 s, 4 s, 8 s, …
# capped at AI_MAX_BACKOFF_SECONDS.
AI_BASE_BACKOFF_SECONDS: float = 2.0

# Hard ceiling on any single back-off sleep.
AI_MAX_BACKOFF_SECONDS: float = 60.0

# Extra buffer added on top of the "retry-after" value the API returns
# (prevents hammering the server the instant the window resets).
AI_RATE_LIMIT_BUFFER_SECONDS: float = 1.0

# ---------------------------------------------------------------------------
# Multi-API Key Rotation  (NVIDIA load balancing)
# ---------------------------------------------------------------------------
# When a single NVIDIA_API_KEY hits rate limits, the system rotates through
# additional keys specified in NVIDIA_API_KEYS (comma-separated env var).
# Falls back to the single NVIDIA_API_KEY if the list is empty.
NVIDIA_API_KEYS_ENV_VAR: str = "NVIDIA_API_KEYS"
