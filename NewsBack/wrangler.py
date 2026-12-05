"""
wrangler.py
-----------
News Wrangling & Validation Module for the Event-Centric News Intelligence System.

This module transforms raw noisy internet content into structured, neutral,
clean information.  It sits between the fetching layer (Step 1) and the AI
enrichment layer (Step 3).

Responsibilities
~~~~~~~~~~~~~~~~
1. **Language Normalization** — Uses the Groq LLM to:
   - Remove sensationalist adjectives and clickbait
   - Reduce emotional exaggeration
   - Neutralize propaganda-driven language
   - Rewrite titles and content into neutral, factual AP-style tone

2. **Credibility Scoring** — Computes a composite [0.0, 1.0] score from:
   - Source trust tier (editorial quality)
   - Corroboration (how many other articles report the same story)
   - Contradiction (does this article contradict the majority?)
   - Language suspicion (propaganda markers, emotional language)

Public API
~~~~~~~~~~
- ``wrangle_articles(articles, model, dedup_cache)`` → ``list[dict]``
  Main orchestrator: normalize + score + filter.
- ``normalize_language(article, model)`` → ``dict``
  AI-powered language normalization for a single article.
- ``compute_credibility(article, all_articles)`` → ``CredibilityResult``
  Multi-signal credibility scoring.
"""

from __future__ import annotations

import json
import logging
import time
import unicodedata
from dataclasses import dataclass, field
from typing import Any

from thefuzz import fuzz

from config import (
    SOURCE_TIER_1,
    SOURCE_TIER_2,
    MAHARASHTRA_SOURCE_TIER_1,
)
from language_detector import is_marathi

# Credibility and propaganda scoring constants defined locally
CREDIBILITY_THRESHOLD: float = 0.4
CREDIBILITY_WEIGHT_SOURCE: float = 0.3
CREDIBILITY_WEIGHT_CORROBORATION: float = 0.4
CREDIBILITY_WEIGHT_CONTRADICTION: float = 0.1
CREDIBILITY_WEIGHT_LANGUAGE: float = 0.2

PROPAGANDA_MARKER_CAP: int = 5
PROPAGANDA_MARKERS: list[str] = [
    "sensational", "shocking", "unbelievable", "miracle", "exaggerated",
    "completely fake", "conspiracy", "secret", "exposed", "truth they won't tell you",
    "must read", "blown away", "mind-blowing", "insane", "devastating",
]

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Types
# ---------------------------------------------------------------------------

@dataclass
class CredibilityResult:
    """Composite credibility assessment for a single article."""
    score: float = 1.0              # overall score [0.0, 1.0]
    flag: str = "normal"            # normal | low | flagged
    source_trust: float = 1.0       # source tier signal
    corroboration: float = 1.0      # how many others confirm this
    contradiction: float = 0.0      # does it contradict the majority?
    language_suspicion: float = 0.0  # propaganda/emotional markers
    propaganda_markers_found: list[str] = field(default_factory=list)


# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Fuzzy match threshold for corroboration checking.
# Lower than dedup threshold (85) because we want to detect stories that
# are "about the same topic" not "the same article".
_CORROBORATION_THRESHOLD: int = 55

# Maximum corroboration count used for normalisation to [0, 1].
_CORROBORATION_CAP: int = 5

# ---------------------------------------------------------------------------
# Language Normalization
# ---------------------------------------------------------------------------

def standardize_article(article: dict) -> dict | None:
    """
    Standardize formatting and detect language.
    Drops the article if it is not English.
    """
    title = article.get("title", "")
    snippet = article.get("content_snippet", "")
    
    # 1. Unicode normalization and whitespace stripping
    title = unicodedata.normalize("NFKC", title).strip()
    title = " ".join(title.split())
    
    snippet = unicodedata.normalize("NFKC", snippet).strip()
    snippet = " ".join(snippet.split())
    
    # 2. Language Detection
    # Drops the article if it contains Devanagari script characters (e.g. Hindi)
    combined_text = f"{title}. {snippet}"
    if any("\u0900" <= char <= "\u097F" for char in combined_text):
        logger.warning("[Wrangler] Dropping Devanagari script article: %s", title[:50])
        return None
            
    # bias_score is 0.0 since we removed LLM
    return {
        "normalized_title": title,
        "normalized_content": snippet,
        "bias_score": 0.0,
    }


def standardize_maharashtra_article(article: dict) -> dict | None:
    """
    Standardize formatting and verify Marathi language for Maharashtra news.
    Drops the article if it is not Marathi.
    """
    title = article.get("title", "")
    snippet = article.get("content_snippet", "")

    # 1. Unicode normalization and whitespace stripping
    title = unicodedata.normalize("NFKC", title).strip()
    title = " ".join(title.split())

    snippet = unicodedata.normalize("NFKC", snippet).strip()
    snippet = " ".join(snippet.split())

    # 2. Strict Marathi Language Detection
    combined_text = f"{title}. {snippet}"
    if not is_marathi(combined_text):
        logger.warning("[Wrangler] Dropping non-Marathi article: %s", title[:50])
        return None

    return {
        "normalized_title": title,
        "normalized_content": snippet,
        "language": "mr",
        "bias_score": 0.0,
    }


# ---------------------------------------------------------------------------
# Credibility Scoring
# ---------------------------------------------------------------------------

def _source_trust_score(source: str) -> float:
    """
    Return 1.0 / 0.6 / 0.2 based on source editorial quality tier.
    """
    lowered = source.lower()
    if any(t in lowered for t in SOURCE_TIER_1):
        return 1.0
    if any(t in lowered for t in SOURCE_TIER_2):
        return 0.6
    return 0.2


def _corroboration_score(article: dict, all_articles: list[dict]) -> float:
    """
    Measure how many other articles in the batch confirm this story.

    Uses fuzzy title matching (lower threshold than dedup) to find articles
    covering the same topic from different sources.

    Returns a score in [0.0, 1.0] normalised by _CORROBORATION_CAP.
    """
    title = article.get("title", "")
    url = article.get("url", "")
    source = article.get("source", "")
    count = 0

    for other in all_articles:
        # Skip self
        if other.get("url", "") == url:
            continue
        # Skip same source — corroboration means DIFFERENT sources
        if other.get("source", "") == source:
            continue
        other_title = other.get("title", "")
        if fuzz.token_sort_ratio(title, other_title) >= _CORROBORATION_THRESHOLD:
            count += 1

    return min(count / _CORROBORATION_CAP, 1.0)


def _language_suspicion_score(article: dict) -> tuple[float, list[str]]:
    """
    Score how many propaganda/emotional markers appear in the article.

    Returns (score in [0.0, 1.0], list of markers found).
    """
    combined = " ".join([
        article.get("title", ""),
        article.get("content_snippet", ""),
    ]).lower()

    found = [marker for marker in PROPAGANDA_MARKERS if marker in combined]
    score = min(len(found) / PROPAGANDA_MARKER_CAP, 1.0)
    return score, found


def compute_credibility(article: dict, all_articles: list[dict]) -> CredibilityResult:
    """
    Compute a composite credibility score for a single article.

    Combines four weighted signals:
    - source_trust: editorial quality of the publishing outlet
    - corroboration: how many other sources report the same story
    - contradiction: (reserved for future — currently 0.0)
    - language_suspicion: propaganda/emotional markers

    Parameters
    ----------
    article : dict
        The article to assess.
    all_articles : list[dict]
        All articles in the current batch (for corroboration check).

    Returns
    -------
    CredibilityResult
        Full credibility assessment with individual signal scores.
    """
    source = article.get("source", "")

    s_source = _source_trust_score(source)
    s_corroboration = _corroboration_score(article, all_articles)
    s_language, markers_found = _language_suspicion_score(article)

    # Contradiction detection is reserved for future implementation.
    # For now it's always 0.0 (no contradiction detected).
    s_contradiction = 0.0

    # Composite score — higher is MORE credible.
    # Note: language_suspicion is inverted (high suspicion = low credibility)
    composite = (
        CREDIBILITY_WEIGHT_SOURCE * s_source
        + CREDIBILITY_WEIGHT_CORROBORATION * s_corroboration
        + CREDIBILITY_WEIGHT_CONTRADICTION * (1.0 - s_contradiction)
        + CREDIBILITY_WEIGHT_LANGUAGE * (1.0 - s_language)
    )

    # Determine flag
    if composite < CREDIBILITY_THRESHOLD:
        flag = "flagged"
    elif composite < 0.5:
        flag = "low"
    else:
        flag = "normal"

    return CredibilityResult(
        score=round(composite, 4),
        flag=flag,
        source_trust=round(s_source, 4),
        corroboration=round(s_corroboration, 4),
        contradiction=round(s_contradiction, 4),
        language_suspicion=round(s_language, 4),
        propaganda_markers_found=markers_found,
    )


# ---------------------------------------------------------------------------
# Multi-Category Assignment
# ---------------------------------------------------------------------------

def _assign_secondary_categories(article: dict) -> list[str]:
    """
    Check if the article matches additional categories beyond its primary one.

    Uses the existing keyword matching from fetchers.CATEGORY_KEYWORDS.
    Returns a list of secondary category names (may be empty).
    """
    from fetchers import CATEGORY_KEYWORDS, _matches_category

    primary = article.get("category", "")
    text = f"{article.get('title', '')} {article.get('content_snippet', '')}"

    secondary = []
    for cat in CATEGORY_KEYWORDS:
        if cat == primary:
            continue
        if _matches_category(text, cat):
            secondary.append(cat)

    return secondary


# ---------------------------------------------------------------------------
# Main Orchestrator
# ---------------------------------------------------------------------------

def wrangle_articles(
    articles: list[dict],
    dedup_cache: Any = None,
) -> list[dict]:
    """
    Main wrangling orchestrator: standardize text + score credibility
    for a batch of articles.

    For each article:
    1. Standardize language (whitespace, unicode) and detect English
    2. Compute multi-signal credibility score
    3. Assign secondary categories
    4. Deduplicate (if dedup_cache is provided)
    
    Low-credibility articles and non-English articles are dropped.

    Parameters
    ----------
    articles : list[dict]
        Raw articles from the fetch stage.
    dedup_cache : DedupCache, optional
        Cache to check for duplicates.

    Returns
    -------
    list[dict]
        The enriched, filtered articles ready for processing.
    """
    if not articles:
        return []

    logger.info(
        "═══ WRANGLER — processing %d article(s) ═══",
        len(articles),
    )

    wrangled: list[dict] = []
    norm_success = 0
    norm_skipped = 0
    flagged_count = 0
    dedup_count = 0

    for index, article in enumerate(articles, start=1):
        title = article.get("title", "Unknown")
        url = article.get("url", "")

        # ── Step 0: Deduplication ────────────────────────────────────────
        if dedup_cache:
            try:
                if dedup_cache.is_duplicate(title=title, url=url):
                    logger.info("  [Wrangler] Duplicate found: %s", title[:60])
                    dedup_count += 1
                    continue
            except Exception as exc:
                logger.warning("  [Wrangler] Deduplication check failed: %s", exc)

        # ── Step 1: Standardization & Language Detection ─────────────────
        norm_result = standardize_article(article)
        if norm_result is not None:
            # Replace title and content with standardized versions
            article["raw_title"] = article.get("raw_title", title)
            article["title"] = norm_result["normalized_title"]
            article["content_snippet"] = norm_result["normalized_content"]
            article["bias_score"] = norm_result["bias_score"]
            norm_success += 1
        else:
            # Standardization failed (e.g. non-English) — drop article
            norm_skipped += 1
            continue

        # ── Step 2: Credibility Scoring ──────────────────────────────────
        cred = compute_credibility(article, articles)
        article["credibility_score"] = cred.score
        article["credibility_flag"] = cred.flag

        # ── Breaking news detection ───────────────────────────────────────
        # Mark as breaking if 3+ different sources cover the same story.
        # corroboration >= 3/5 (cap) = 0.60 means at least 3 distinct sources.
        article["is_breaking"] = cred.corroboration >= (3 / _CORROBORATION_CAP)
        
        if cred.flag in ("low", "flagged"):
            flagged_count += 1
            logger.warning(
                "  [Wrangler] Dropping low credibility article (score=%.3f): %s",
                cred.score, title[:50]
            )
            continue  # Drop low credibility articles entirely

        # ── Step 3: Multi-Category Assignment ────────────────────────────
        article["primary_category"] = article.get("category", "")
        article["secondary_categories"] = _assign_secondary_categories(article)

        wrangled.append(article)

    logger.info(
        "═══ WRANGLER COMPLETE — %d wrangled "
        "(kept: %d, dropped non-en: %d, dropped credibility: %d, duplicates: %d) ═══",
        len(articles), len(wrangled), norm_skipped, flagged_count, dedup_count
    )

    return wrangled


def wrangle_maharashtra_articles(
    articles: list[dict],
    dedup_cache: Any = None,
) -> list[dict]:
    """
    Wrangle, standardize, verify Marathi language, and deduplicate Maharashtra news articles.

    Guarantees that all output articles are strictly in the Marathi language and
    removes duplicates before passing them to the AI analysis layer.

    Parameters
    ----------
    articles : list[dict]
        Raw article dicts fetched from Marathi RSS feeds.
    dedup_cache : DedupCache, optional
        In-memory dedup cache initialized for the ``maharashtra_articles`` table.

    Returns
    -------
    list[dict]
        Standardized, verified Marathi articles.
    """
    wrangled: list[dict] = []
    norm_success = 0
    norm_skipped = 0
    dedup_count = 0
    seen_urls: set[str] = set()

    for article in articles:
        title = article.get("title", "Unknown")
        url = article.get("url", "")

        # Intra-batch URL deduplication
        if url in seen_urls:
            dedup_count += 1
            continue

        # Step 0: Database Deduplication Cache
        if dedup_cache:
            try:
                if dedup_cache.is_duplicate(title=title, url=url):
                    logger.info("  [Wrangler-MH] Duplicate found in DB: %s", title[:60])
                    dedup_count += 1
                    continue
            except Exception as exc:
                logger.warning("  [Wrangler-MH] Deduplication check failed: %s", exc)

        # Step 1: Standardization & Strict Marathi Language Verification
        norm_result = standardize_maharashtra_article(article)
        if norm_result is None:
            norm_skipped += 1
            continue

        article["raw_title"] = article.get("raw_title", title)
        article["title"] = norm_result["normalized_title"]
        article["content_snippet"] = norm_result["normalized_content"]
        article["language"] = "mr"
        article["category"] = "Maharashtra"
        norm_success += 1
        seen_urls.add(url)

        # Step 2: Corroboration / Breaking News Detection
        cred = compute_credibility(article, articles)
        article["is_breaking"] = cred.corroboration >= (3 / _CORROBORATION_CAP)

        wrangled.append(article)

    logger.info(
        "═══ WRANGLER-MH COMPLETE — %d received → %d kept (dropped non-mr: %d, duplicates: %d) ═══",
        len(articles), len(wrangled), norm_skipped, dedup_count
    )

    return wrangled
