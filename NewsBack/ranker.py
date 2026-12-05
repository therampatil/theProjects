"""
ranker.py
---------
Cheap, zero-network article scoring and ranking for the News Curation Agent.

Why rank? (Improvement 4)
~~~~~~~~~~~~~~~~~~~~~~~~~
After fetching, articles enter the LLM queue in feed order.  When
``MAX_TOTAL_ARTICLES_PER_RUN`` trims the list, the articles that survive are
simply the *first* ones fetched — not necessarily the best.  Ranking by a
quality proxy score before the cap ensures the most valuable articles reach
the LLM, regardless of which fetcher or feed produced them first.

Scoring is intentionally cheap: it uses only fields already present in
every article dict (title, content_snippet, source, category).  No extra
network calls, no NLP models — just arithmetic that runs in microseconds.

Score components
~~~~~~~~~~~~~~~~
snippet_length   (weight: SCORE_WEIGHT_SNIPPET_LENGTH)
    Normalised length of ``content_snippet`` capped at 800 chars.
    Longer snippets → more information for the LLM to work with.

keyword_density  (weight: SCORE_WEIGHT_KEYWORD_DENSITY)
    Fraction of this category's keywords that appear in
    ``title + content_snippet`` (capped at 1.0).
    Higher density → article is more on-topic.

source_tier      (weight: SCORE_WEIGHT_SOURCE_TIER)
    Categorical signal for editorial quality:
      Tier 1 (premier outlets) → 1.0
      Tier 2 (mainstream)      → 0.6
      everything else          → 0.2

Public API
~~~~~~~~~~
- ``score_article(article, category_keywords)`` → ``float``
- ``rank_articles(articles)``                   → sorted ``list[dict]``
"""

from __future__ import annotations

import logging

from config import (
    SCORE_WEIGHT_RECENCY,
    SCORE_WEIGHT_SNIPPET_LENGTH,
    SCORE_WEIGHT_KEYWORD_DENSITY,
    SCORE_WEIGHT_SOURCE_TIER,
    SOURCE_TIER_1,
    SOURCE_TIER_2,
)
from fetchers import CATEGORY_KEYWORDS

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Internal constants
# ---------------------------------------------------------------------------

# Cap used to normalise snippet length to [0, 1].
# Matches cleaner._MAX_SNIPPET_CHARS so a full-length snippet scores 1.0.
_SNIPPET_LENGTH_MAX: int = 800


# ---------------------------------------------------------------------------
# Scoring helpers
# ---------------------------------------------------------------------------

def _snippet_length_score(snippet: str) -> float:
    """Normalised snippet length in [0.0, 1.0]."""
    return min(len(snippet), _SNIPPET_LENGTH_MAX) / _SNIPPET_LENGTH_MAX


def _keyword_density_score(title: str, snippet: str, category: str) -> float:
    """
    Fraction of the category's keyword list that appears in
    ``title + snippet`` (case-insensitive), capped at 1.0.
    """
    keywords = CATEGORY_KEYWORDS.get(category, [])
    if not keywords:
        return 0.0
    combined = (title + " " + snippet).lower()
    hits = sum(1 for kw in keywords if kw in combined)
    return min(hits / len(keywords), 1.0)


def _source_tier_score(source: str) -> float:
    """
    Return 1.0 / 0.6 / 0.2 based on which tier the source belongs to.
    Matching is case-insensitive substring so partial names work fine.
    """
    lowered = source.lower()
    if any(t in lowered for t in SOURCE_TIER_1):
        return 1.0
    if any(t in lowered for t in SOURCE_TIER_2):
        return 0.6
    return 0.2


def _recency_score(article: dict) -> float:
    """
    Return a freshness bonus in [0.0, 1.0].

    Articles published within the last 1 hour score 1.0.
    Linear decay to 0.0 at 3 hours. Undated articles score 0.0.
    """
    from datetime import datetime, timezone

    raw_ts = article.get("published_at", "")
    if not raw_ts:
        return 0.0

    try:
        ts = datetime.fromisoformat(raw_ts.replace("Z", "+00:00"))
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=timezone.utc)
        age_hours = (datetime.now(timezone.utc) - ts).total_seconds() / 3600.0
    except (ValueError, TypeError):
        return 0.0

    if age_hours <= 1.0:
        return 1.0
    if age_hours >= 3.0:
        return 0.0

    # Linear decay from 1.0 at 1h to 0.0 at 3h
    return 1.0 - (age_hours - 1.0) / 2.0


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

def score_article(article: dict) -> float:
    """
    Compute a composite quality score for a single article dict.

    The score is a weighted sum of three normalised components:
    snippet length, category keyword density, and source tier.

    Parameters
    ----------
    article : dict
        Standard article dict with keys ``title``, ``content_snippet``,
        ``source``, and ``category``.

    Returns
    -------
    float
        Composite score ≥ 0.  Higher is better.
    """
    title    = article.get("title", "")
    snippet  = article.get("content_snippet", "")
    source   = article.get("source", "")
    category = article.get("category", "")

    s_rec  = _recency_score(article)
    s_len  = _snippet_length_score(snippet)
    s_kw   = _keyword_density_score(title, snippet, category)
    s_tier = _source_tier_score(source)

    score = (
        SCORE_WEIGHT_RECENCY         * s_rec
        + SCORE_WEIGHT_SNIPPET_LENGTH  * s_len
        + SCORE_WEIGHT_KEYWORD_DENSITY * s_kw
        + SCORE_WEIGHT_SOURCE_TIER     * s_tier
    )

    logger.debug(
        "  [Ranker] %-60s  rec=%.2f  len=%.2f  kw=%.2f  tier=%.1f  → score=%.3f",
        (title[:57] + "…") if len(title) > 60 else title,
        s_rec,
        s_len,
        s_kw,
        s_tier,
        score,
    )

    return score


def rank_articles(articles: list[dict]) -> list[dict]:
    """
    Return ``articles`` sorted descending by quality score.

    Articles with no ``content_snippet`` and unknown sources naturally
    fall to the bottom, so the LLM cap removes the weakest candidates.

    Parameters
    ----------
    articles : list[dict]
        Flat list of article dicts from all fetchers.

    Returns
    -------
    list[dict]
        Same articles, re-ordered best-first.  Original list is unmodified.

    Example
    -------
    >>> ranked = rank_articles(raw_articles)
    >>> ranked[:36]   # top 36 go to the LLM
    """
    scored = [(score_article(a), a) for a in articles]
    scored.sort(key=lambda t: t[0], reverse=True)

    if scored:
        logger.info(
            "  [Ranker] %d articles ranked  "
            "(top score=%.3f, bottom score=%.3f)",
            len(scored),
            scored[0][0],
            scored[-1][0],
        )

    return [a for _, a in scored]
