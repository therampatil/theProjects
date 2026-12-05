import logging
from datetime import datetime, timedelta, timezone
from typing import Optional, List
from sqlalchemy.orm import Session

from app.models.notification import Notification
from app.models.centralized_content import CentralizedContent
from app.models.user import User
from app.models.bookmark import Bookmark
from app.schemas.notification import NotificationCreate
from app.services.smart_notification_service import SmartNotificationService

logger = logging.getLogger(__name__)

class NotificationTriggerService:
    """
    Centralized Notification Content Builder and Trigger Layer.
    Determines WHAT the notification says, WHERE it links, and WHO gets it.
    """

    @staticmethod
    def _has_recent_notification(db: Session, user_id: int, notif_type: str, category: str, deep_link: str = None, hours: int = 24) -> bool:
        """Idempotency check: returns True if a similar notification was sent recently."""
        cutoff = datetime.now(timezone.utc) - timedelta(hours=hours)
        query = db.query(Notification).filter(
            Notification.user_id == user_id,
            Notification.type == notif_type,
            Notification.category == category,
            Notification.created_at >= cutoff
        )
        if deep_link:
            query = query.filter(Notification.deep_link == deep_link)
        return query.first() is not None

    @staticmethod
    def trigger_breaking_news(db: Session, article: CentralizedContent) -> int:
        """Triggered from the Ingestion Pipeline when a 'topHeadlines' widget_type is detected."""
        logger.info(f"Triggering breaking news for article: {article.title}")
        users = db.query(User).all()
        count = 0
        deep_link = f"/article/{article.id}"
        
        for user in users:
            # 1. Do not re-send this exact article to the user
            if NotificationTriggerService._has_recent_notification(db, user.id, "breaking_news", "breaking", deep_link=deep_link):
                continue

            # 2. Rate-limit breaking news pushes: do not send breaking news more than once every 30 minutes to the same user
            if NotificationTriggerService._has_recent_notification(db, user.id, "breaking_news", "breaking", hours=0.5):
                logger.info("Silencing breaking news push for user %s: already received breaking news within 30 min", user.id)
                continue
            
            notification = NotificationCreate(
                type="breaking_news",
                title="🚨 Major breaking news",
                body=article.title,
                category="breaking",
                deep_link=deep_link,
                image_url=article.structured_data.get("image_url") if article.structured_data else None,
                is_push=True
            )
            try:
                SmartNotificationService.dispatch_notification(db, user.id, notification)
                count += 1
            except Exception as e:
                logger.error(f"FCM/Dispatch failure for breaking news user {user.id}: {e}")
        return count

    @staticmethod
    def trigger_afternoon_checkin(db: Session, user: User) -> bool:
        """Triggered from Afternoon Check-in Job at 1:00 PM."""
        if not user.notif_afternoon:
            return False

        if NotificationTriggerService._has_recent_notification(db, user.id, "system", "afternoon", hours=20):
            return False

        notification = NotificationCreate(
            type="system",
            title="Missed anything? 📰",
            body="Here's what's trending right now. Catch up on the latest stories.",
            category="afternoon",
            deep_link="/home",
            is_push=True
        )
        try:
            SmartNotificationService.dispatch_notification(db, user.id, notification)
            return True
        except Exception as e:
            logger.error(f"Afternoon checkin notif failure for user {user.id}: {e}")
            return False

    @staticmethod
    def trigger_daily_12(db: Session, user: User) -> bool:
        """Triggered from the Scheduler Service every morning."""
        if not user.notif_morning:
            return False
            
        if NotificationTriggerService._has_recent_notification(db, user.id, "daily_12", "daily12", hours=20):
            return False

        notification = NotificationCreate(
            type="daily_12",
            title="Your Daily 12 is ready",
            body="12 stories that matter today — in just a few minutes.",
            category="daily12",
            deep_link="/home",
            is_push=True
        )
        try:
            SmartNotificationService.dispatch_notification(db, user.id, notification)
            return True
        except Exception as e:
            logger.error(f"Daily 12 notif failure for user {user.id}: {e}")
            return False

    @staticmethod
    def trigger_followed_topic(db: Session, user_id: int, article: CentralizedContent, topic_key: str) -> bool:
        """Triggered from the Story Update Detection Service."""
        deep_link = f"/article/{article.id}"
        if NotificationTriggerService._has_recent_notification(db, user_id, "followed_topic", "followed_topic", deep_link=deep_link):
            return False
            
        notification = NotificationCreate(
            type="followed_topic",
            title=f"Update on: {topic_key}",
            body=article.title,
            category="followed_topic",
            deep_link=deep_link,
            image_url=article.structured_data.get("image_url") if article.structured_data else None,
            is_push=False # Optional as per rules, defaulting to False to avoid noise
        )
        try:
            SmartNotificationService.dispatch_notification(db, user_id, notification)
            return True
        except Exception as e:
            logger.error(f"Followed topic notif failure for user {user_id}: {e}")
            return False

    @staticmethod
    def trigger_perspective_update(db: Session, user_id: int, article: CentralizedContent) -> bool:
        """Triggered when contextual info is added to an article."""
        deep_link = f"/article/{article.id}"
        if NotificationTriggerService._has_recent_notification(db, user_id, "perspective_update", "general", deep_link=deep_link):
            return False
            
        notification = NotificationCreate(
            type="perspective_update",
            title="Perspective updated",
            body="We've added new context to this story.",
            category="general",
            deep_link=deep_link,
            is_push=False
        )
        try:
            SmartNotificationService.dispatch_notification(db, user_id, notification)
            return True
        except Exception as e:
            logger.error(f"Perspective notif failure for user {user_id}: {e}")
            return False

    @staticmethod
    def trigger_poll_result(db: Session, poll_id: str, poll_title: str) -> int:
        """Triggered when a poll concludes."""
        users = db.query(User).all()
        count = 0
        deep_link = f"/poll/{poll_id}"
        
        for user in users:
            if NotificationTriggerService._has_recent_notification(db, user.id, "poll_result", "general", deep_link=deep_link):
                continue
                
            notification = NotificationCreate(
                type="poll_result",
                title="The Divide results are in",
                body="See how Nez readers voted.",
                category="general",
                deep_link=deep_link,
                is_push=False
            )
            try:
                SmartNotificationService.dispatch_notification(db, user.id, notification)
                count += 1
            except Exception as e:
                logger.error(f"Poll result notif failure for user {user.id}: {e}")
        return count

    @staticmethod
    def trigger_weekly_recap(db: Session, user: User) -> bool:
        """Triggered from Scheduler Service on Sundays."""
        if not user.notif_weekly:
            return False
            
        if NotificationTriggerService._has_recent_notification(db, user.id, "weekly_recap", "weekly_recap", hours=48):
            return False

        notification = NotificationCreate(
            type="weekly_recap",
            title="Your week in Nez",
            body="Catch up on the stories that shaped this week.",
            category="weekly_recap",
            deep_link="/following", # or /weekly-recap if it exists
            is_push=True
        )
        try:
            SmartNotificationService.dispatch_notification(db, user.id, notification)
            return True
        except Exception as e:
            logger.error(f"Weekly recap notif failure for user {user.id}: {e}")
            return False

    @staticmethod
    def trigger_streak_reminder(db: Session, user_id: int, streak_days: int) -> bool:
        """Triggered from Scheduler Service if a streak might break."""
        if NotificationTriggerService._has_recent_notification(db, user_id, "streak_reminder", "streak", hours=20):
            return False

        notification = NotificationCreate(
            type="streak_reminder",
            title="Keep your Nez streak alive 🔥",
            body=f"You are on a {streak_days}-day streak. Take a few minutes to catch up on today's stories.",
            category="streak",
            deep_link="/home",
            is_push=True
        )
        try:
            SmartNotificationService.dispatch_notification(db, user_id, notification)
            return True
        except Exception as e:
            logger.error(f"Streak reminder notif failure for user {user_id}: {e}")
            return False

    @staticmethod
    def trigger_saved_story_update(db: Session, article: CentralizedContent) -> int:
        """Triggered when an article is meaningfully updated."""
        deep_link = f"/article/{article.id}"
        
        # Get users who bookmarked this article
        bookmarks = db.query(Bookmark).filter(Bookmark.article_id == article.id).all()
        count = 0
        
        for bookmark in bookmarks:
            if NotificationTriggerService._has_recent_notification(db, bookmark.user_id, "saved_story_update", "general", deep_link=deep_link):
                continue
                
            notification = NotificationCreate(
                type="saved_story_update",
                title="Saved story updated",
                body="New information has been added to a story you saved.",
                category="general",
                deep_link=deep_link,
                image_url=article.structured_data.get("image_url") if article.structured_data else None,
                is_push=False
            )
            try:
                SmartNotificationService.dispatch_notification(db, bookmark.user_id, notification)
                count += 1
            except Exception as e:
                logger.error(f"Saved story update notif failure for user {bookmark.user_id}: {e}")
        return count

    @staticmethod
    def trigger_system_announcement(db: Session, title: str, body: str, deep_link: str = "/home", is_push: bool = False) -> int:
        """Triggered manually for broad announcements."""
        users = db.query(User).all()
        count = 0
        
        for user in users:
            notification = NotificationCreate(
                type="system",
                title=title,
                body=body,
                category="general",
                deep_link=deep_link,
                is_push=is_push
            )
            try:
                SmartNotificationService.dispatch_notification(db, user.id, notification)
                count += 1
            except Exception as e:
                logger.error(f"System notif failure for user {user.id}: {e}")
        return count
