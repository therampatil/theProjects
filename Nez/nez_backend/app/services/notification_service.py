from sqlalchemy.orm import Session
from typing import List, Optional
from app.models.notification import Notification
from app.schemas.notification import NotificationCreate
from app.repositories.notification_repository import NotificationRepository, FCMTokenRepository
from app.services.fcm_service import FCMService
import logging

logger = logging.getLogger(__name__)


class NotificationService:


    @staticmethod
    def send_push_to_user(
        db: Session,
        user_id: int,
        notification: NotificationCreate,
    ):
        """Send push notification to all user's devices"""
        tokens_obj = FCMTokenRepository.get_user_tokens(db, user_id)
        tokens = list(dict.fromkeys([t.token for t in tokens_obj if t.token]))

        if not tokens:
            logger.info(f"No FCM tokens found for user {user_id}")
            return

        # Channel mapping matching Android Notification Channels in nez_app
        CHANNEL_MAP = {
            "breaking": "nez_breaking",
            "daily12": "nez_morning",
            "afternoon": "nez_afternoon",
            "streak": "nez_streak",
            "weekly_recap": "nez_weekly",
            "followed_topic": "nez_followed",
            "worth_your_time": "nez_followed",
        }
        channel_id = CHANNEL_MAP.get(notification.category, "nez_general_high")

        # Build data payload (all values must be strings for Firebase)
        data = {
            "category": str(notification.category or "general"),
            "type": str(notification.type or "general"),
        }
        if notification.deep_link:
            data["deep_link"] = str(notification.deep_link)
        if getattr(notification, "article_id", None):
            data["article_id"] = str(notification.article_id)
            if "deep_link" not in data:
                data["deep_link"] = f"/article/{notification.article_id}"
        if notification.image_url:
            data["image_url"] = str(notification.image_url)

        # Send high-priority multicast with correct channel
        result = FCMService.send_multicast(
            tokens=tokens,
            title=notification.title,
            body=notification.body,
            data=data,
            channel_id=channel_id,
        )
        logger.info(f"Push notification sent to user {user_id} on channel {channel_id}: {result}")
        
        # Cleanup invalid tokens
        failed_tokens = result.get("failed_tokens", [])
        for token in failed_tokens:
            logger.info(f"Removing invalid FCM token for user {user_id}: {token}")
            FCMTokenRepository.delete_token(db, token)

    @staticmethod
    def dispatch(
        db: Session,
        user_id: int,
        notification: NotificationCreate,
        send_push: bool = True
    ) -> Notification:
        """Centralized dispatcher to create in-app notification and optionally send push."""
        # Create notification in database
        db_notification = NotificationRepository.create_notification(db, user_id, notification)

        # Send push notification if enabled
        if send_push:
            NotificationService.send_push_to_user(db, user_id, notification)

        return db_notification

    @staticmethod
    def create_followed_story_notification(
        db: Session,
        user_id: int,
        story_title: str,
        deep_link: str,
    ) -> Notification:
        """Create notification for followed story update"""
        notification = NotificationCreate(
            type="followed_topic",
            category="nez_followed",
            title="Story Update",
            body=f'New update for "{story_title}"',
            deep_link=deep_link,
        )
        return NotificationService.dispatch(db, user_id, notification)

    @staticmethod
    def create_preference_based_notification(
        db: Session,
        user_id: int,
        article_title: str,
        deep_link: str,
        category: str,
    ) -> Notification:
        """Create notification for new article matching user preferences"""
        notification = NotificationCreate(
            type="breaking_news",
            category="nez_breaking",
            title=f"New {category.title()} Article",
            body=article_title,
            deep_link=deep_link,
        )
        return NotificationService.dispatch(db, user_id, notification)
