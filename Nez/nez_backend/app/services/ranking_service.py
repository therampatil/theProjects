"""Ranking service — scores and sorts articles from the news DB by
recency and user category preferences."""

import logging
from datetime import datetime, timedelta, timezone
from typing import List

from sqlalchemy import func
from sqlalchemy.orm import Session

from app.models.news_article import NewsArticle
from app.core.constants.ranking import (
    RECENCY_SCORE_TODAY,
    RECENCY_SCORE_1_DAY,
    RECENCY_SCORE_2_DAYS,
    RECENCY_SCORE_OLD,
    DEFAULT_CATEGORY_WEIGHT,
    DEFAULT_FEED_LIMIT,
    MAX_FEED_LIMIT,
)

logger = logging.getLogger(__name__)


def _recency_score(published_or_created_at: datetime) -> float:
    """Score based on how recently an article was published/created."""
    if not published_or_created_at:
        return RECENCY_SCORE_OLD

    now = datetime.now(timezone.utc)
    # Handle naive datetimes from DB
    ts = published_or_created_at
    if ts.tzinfo is None:
        ts = ts.replace(tzinfo=timezone.utc)
    age = now - ts

    if age < timedelta(hours=6):
        return RECENCY_SCORE_TODAY * 1.2  # Extra boost for breaking / ultra-fresh news (< 6h)
    elif age < timedelta(hours=12):
        return RECENCY_SCORE_TODAY
    elif age < timedelta(days=1):
        return RECENCY_SCORE_1_DAY
    elif age < timedelta(days=2):
        return RECENCY_SCORE_2_DAYS
    else:
        return RECENCY_SCORE_OLD


def _category_score(category: str, user_preferences: dict) -> float:
    """Score based on user's preference for this category."""
    if not category or not user_preferences:
        return DEFAULT_CATEGORY_WEIGHT
    
    scores = []
    for cat in category.split(","):
        scores.append(user_preferences.get(cat.strip(), DEFAULT_CATEGORY_WEIGHT))
        
    return max(scores) if scores else DEFAULT_CATEGORY_WEIGHT


def rank_articles(
    news_db: Session,
    user_preferences: dict,
    limit: int = DEFAULT_FEED_LIMIT,
) -> List[NewsArticle]:
    """Fetch articles from the news DB and rank them with personalised scoring."""
    limit = min(limit, MAX_FEED_LIMIT)

    # Fetch a larger pool to rank from (3x limit for good variety, freshest published first).
    pool_size = min(limit * 3, MAX_FEED_LIMIT)
    articles = (
        news_db.query(NewsArticle)
        .order_by(func.coalesce(NewsArticle.published_at, NewsArticle.created_at).desc())
        .limit(pool_size)
        .all()
    )

    # Score each article
    scored = []
    for article in articles:
        recency = _recency_score(article.published_at or article.created_at)
        category = _category_score(article.category, user_preferences)
        total_score = recency + category
        scored.append((total_score, article))

    # Sort by total score descending
    scored.sort(key=lambda x: x[0], reverse=True)

    ranked_articles = [article for _, article in scored[:limit]]

    logger.debug(
        "Ranked %d articles from pool of %d with %d preference weights",
        len(ranked_articles), len(articles), len(user_preferences),
    )

    return ranked_articles
