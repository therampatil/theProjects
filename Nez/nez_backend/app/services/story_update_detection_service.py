"""Background service to detect and link story updates.

This service runs periodically to:
1. Scan new articles in the news DB
2. Match them to existing followed stories based on keywords, categories, etc.
3. Create StoryUpdate records to link updates to original stories
4. Send push notifications to users who follow those stories
"""

import logging
from typing import List, Set, Dict
from sqlalchemy.orm import Session
from datetime import datetime, timedelta

from app.models.followed_story import FollowedStory, StoryUpdate
from app.models.centralized_content import CentralizedContent
from app.services.notification_trigger_service import NotificationTriggerService
from app.schemas.notification import NotificationCreate

logger = logging.getLogger(__name__)


def extract_keywords(text: str) -> Set[str]:
    """Extract meaningful keywords from text for matching."""
    # Simple keyword extraction - remove common words
    stop_words = {
        'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
        'of', 'with', 'by', 'from', 'is', 'are', 'was', 'were', 'been', 'be',
        'have', 'has', 'had', 'this', 'that', 'these', 'those', 'it', 'its',
    }
    
    words = text.lower().split()
    keywords = {
        w.strip('.,!?;:') for w in words
        if len(w) > 3 and w.lower() not in stop_words
    }
    return keywords


def calculate_similarity(story_key: str, article_title: str, article_category: str) -> float:
    """Calculate how similar an article is to a story.
    
    Returns a score from 0.0 to 1.0.
    """
    story_keywords = extract_keywords(story_key.replace('-', ' '))
    title_keywords = extract_keywords(article_title)
    
    if not story_keywords or not title_keywords:
        return 0.0
    
    # Calculate keyword overlap
    common = story_keywords.intersection(title_keywords)
    similarity = len(common) / len(story_keywords)
    
    # Boost if category matches
    if article_category and article_category.lower() in story_key.lower():
        similarity += 0.3
    
    return min(similarity, 1.0)


def detect_story_updates(
    user_db: Session,
    news_db: Session,
    hours_lookback: int = 24,
    similarity_threshold: float = 0.4,
    send_notifications: bool = True,
) -> int:
    """Detect new articles that are updates to followed stories.
    
    Returns the number of new updates detected.
    """
    
    # Get all unique story keys being followed
    all_stories = user_db.query(FollowedStory).all()
    if not all_stories:
        return 0
    
    story_keys = list({s.story_key for s in all_stories})
    
    # Get recent articles that might be updates
    cutoff = datetime.utcnow() - timedelta(hours=hours_lookback)
    recent_articles = (
        news_db.query(CentralizedContent)
        .filter(CentralizedContent.fetched_at >= cutoff)
        .all()
    )
    
    if not recent_articles:
        return 0
    
    # Check each story for potential updates
    updates_added = 0
    # Track notifications to send: story_key -> article
    notifications_to_send: Dict[str, CentralizedContent] = {}
    
    # Batch-load ALL existing story update article IDs to avoid N+1 queries.
    # Previously, this was a separate DB query inside the per-story_key loop.
    all_existing = (
        user_db.query(StoryUpdate.story_key, StoryUpdate.article_id)
        .filter(StoryUpdate.story_key.in_(story_keys))
        .all()
    )
    existing_by_story: Dict[str, Set[int]] = {}
    for sk, aid in all_existing:
        existing_by_story.setdefault(sk, set()).add(aid)

    for story_key in story_keys:
        existing_ids = existing_by_story.get(story_key, set())
        
        # Find matching articles
        for article in recent_articles:
            if article.id in existing_ids:
                continue
            
            # Calculate similarity
            similarity = calculate_similarity(
                story_key,
                article.title,
                article.category or '',
            )
            
            if similarity >= similarity_threshold:
                # Create story update link
                update = StoryUpdate(
                    story_key=story_key,
                    article_id=article.id,
                    update_type='related',
                )
                user_db.add(update)
                updates_added += 1
                
                # Track for notification (only send one per story)
                if story_key not in notifications_to_send:
                    notifications_to_send[story_key] = article
                
                logger.info(
                    "Linked article %s to story %s (similarity: %.2f)",
                    article.id, story_key, similarity
                )
    
    if updates_added > 0:
        user_db.commit()
        logger.info("Detected %d new story updates", updates_added)
        
        # Send notifications to users who follow these stories
        if send_notifications and notifications_to_send:
            _send_update_notifications(user_db, all_stories, notifications_to_send)
    
    if send_notifications:
        for article in recent_articles:
            NotificationTriggerService.trigger_saved_story_update(user_db, article)
            
    return updates_added


def _send_update_notifications(
    user_db: Session,
    all_stories: List[FollowedStory],
    notifications_to_send: Dict[str, CentralizedContent],
):
    """Send push notifications to users for story updates."""
    # Group stories by user
    user_story_map: Dict[int, List[FollowedStory]] = {}
    for story in all_stories:
        if story.user_id not in user_story_map:
            user_story_map[story.user_id] = []
        user_story_map[story.user_id].append(story)
    
    # Send notifications
    for user_id, user_stories in user_story_map.items():
        for story in user_stories:
            if story.story_key in notifications_to_send:
                article = notifications_to_send[story.story_key]
                
                try:
                    NotificationTriggerService.trigger_followed_topic(
                        db=user_db,
                        user_id=user_id,
                        article=article,
                        topic_key=story.story_title or story.story_key,
                    )
                    logger.info(
                        "Sent notification to user %s for story update %s",
                        user_id, story.story_key
                    )
                except Exception as e:
                    logger.error(
                        "Failed to send notification to user %s: %s",
                        user_id, e
                    )



def manually_link_update(
    user_db: Session,
    story_key: str,
    article_id: int,
    update_type: str = 'related',
) -> StoryUpdate:
    """Manually link an article as an update to a story."""
    
    # Check if already linked
    existing = (
        user_db.query(StoryUpdate)
        .filter(
            StoryUpdate.story_key == story_key,
            StoryUpdate.article_id == article_id,
        )
        .first()
    )
    
    if existing:
        return existing
    
    update = StoryUpdate(
        story_key=story_key,
        article_id=article_id,
        update_type=update_type,
    )
    
    user_db.add(update)
    user_db.commit()
    user_db.refresh(update)
    
    logger.info("Manually linked article %s to story %s", article_id, story_key)
    return update
