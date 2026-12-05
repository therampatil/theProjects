"""
trending_extractor.py
---------------------
"Trending Topics" — Zero-LLM-cost daily feature.

Queries the articles table to find topics that appear in 5+ articles in
the past 24 hours, ranks them by article count, and saves the results to
the ``trending_topics`` Supabase table.

This is entirely SQL-based: no LLM calls, no network calls beyond the DB
query.  Safe to call on every pipeline cycle — results just get refreshed.
"""

from __future__ import annotations

import logging
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from typing import Any

from supabase import Client

from database import save_trending_topics

logger = logging.getLogger(__name__)

# Minimum number of distinct articles for a topic to be considered "trending".
MIN_ARTICLES_FOR_TRENDING: int = 3

# How many hours back to look for articles.
LOOKBACK_HOURS: int = 24

# Maximum number of trending topics to surface.
MAX_TRENDING_TOPICS: int = 10


def compute_trending_topics(client: Client) -> list[dict[str, Any]]:
    """
    Query the articles table and aggregate articles by ``topic_of_news``.

    Returns
    -------
    list[dict]
        Top trending topics, each with:
          - topic          : str
          - article_count  : int
          - categories     : list[str]  (unique categories that cover this topic)
        Sorted descending by article_count.
    """
    cutoff = (datetime.now(timezone.utc) - timedelta(hours=LOOKBACK_HOURS)).isoformat()

    try:
        response = (
            client.table("articles")
            .select("topic_of_news, category")
            .gte("created_at", cutoff)
            .neq("topic_of_news", "")
            .execute()
        )
        rows = response.data or []
    except Exception as exc:
        logger.error("[Trending] Failed to fetch articles for trending topics: %s", exc)
        return []

    if not rows:
        logger.info("[Trending] No articles in last %dh — nothing to trend.", LOOKBACK_HOURS)
        return []

    # Aggregate: count articles per topic, collect unique categories
    topic_counts: dict[str, int]       = defaultdict(int)
    topic_categories: dict[str, set]   = defaultdict(set)

    for row in rows:
        topic = (row.get("topic_of_news") or "").strip()
        cat   = (row.get("category") or "").strip()
        if not topic:
            continue
        topic_counts[topic] += 1
        if cat:
            topic_categories[topic].add(cat)

    # Filter to topics that hit the minimum threshold
    trending = [
        {
            "topic":         topic,
            "article_count": count,
            "categories":    sorted(topic_categories[topic]),
        }
        for topic, count in topic_counts.items()
        if count >= MIN_ARTICLES_FOR_TRENDING
    ]

    # Sort by article count descending, cap at MAX_TRENDING_TOPICS
    trending.sort(key=lambda t: t["article_count"], reverse=True)
    trending = trending[:MAX_TRENDING_TOPICS]

    logger.info(
        "[Trending] Found %d trending topic(s) (min %d articles, last %dh).",
        len(trending), MIN_ARTICLES_FOR_TRENDING, LOOKBACK_HOURS,
    )
    for t in trending:
        logger.debug(
            "  [Trending]   %-50s  articles=%d  categories=%s",
            t["topic"][:50], t["article_count"], t["categories"],
        )

    return trending


def extract_and_save_trending(client: Client) -> int:
    """
    Compute trending topics and persist them to the ``trending_topics`` table.

    Returns the number of topics saved.  Safe to call on every pipeline cycle.
    """
    logger.info("═══ Trending Topics — computing ═══")

    topics = compute_trending_topics(client)
    if not topics:
        logger.info("[Trending] No topics met the threshold — skipping save.")
        return 0

    saved = save_trending_topics(client, topics)
    logger.info("═══ Trending Topics — complete (%d saved) ═══", saved)
    return saved
