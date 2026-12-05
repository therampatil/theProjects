from sqlalchemy.orm import Session
from typing import Optional
from datetime import datetime, time, timezone
import logging

from app.models.notification import Notification
from app.models.user import User
from app.schemas.notification import NotificationCreate
from app.services.notification_service import NotificationService

logger = logging.getLogger(__name__)

class SmartNotificationService:
    """
    Implements the 'Calm the Noise' notification philosophy.
    Acts as the Smart Dispatcher to decide if an event should interrupt the user.
    """

    @staticmethod
    def _is_in_quiet_hours(current_time: datetime, start_str: str, end_str: str) -> bool:
        try:
            start_hour, start_minute = map(int, start_str.split(':'))
            end_hour, end_minute = map(int, end_str.split(':'))
            
            start_time = time(start_hour, start_minute)
            end_time = time(end_hour, end_minute)
            curr_time = current_time.time()
            
            if start_time < end_time:
                return start_time <= curr_time <= end_time
            else:
                return curr_time >= start_time or curr_time <= end_time
        except Exception as e:
            logger.error(f"Error parsing quiet hours: {e}")
            return False

    @staticmethod
    def _should_send_push(user: User, category: str, current_time: datetime) -> bool:
        # 1. Global anti-burst protection: NEVER send two push notifications within 60 seconds
        if user.last_push_sent_at:
            delta_seconds = (current_time - user.last_push_sent_at).total_seconds()
            if delta_seconds < 60:
                logger.info(
                    "Silencing push for user %s: anti-burst triggered (last push sent %.1fs ago).",
                    user.id, delta_seconds,
                )
                return False

        # 2. Minor updates should NEVER send a push
        if category == "minor_update":
            return False

        # 3. Breaking News cooldown: at least 15 minutes between breaking news pushes
        if category == "breaking" and user.last_push_sent_at:
            delta_seconds = (current_time - user.last_push_sent_at).total_seconds()
            if delta_seconds < 900:  # 15 minutes
                logger.info(
                    "Silencing breaking push for user %s: breaking cooldown (last push %.1f mins ago).",
                    user.id, delta_seconds / 60,
                )
                return False

        # 4. Daily12, Weekly Recap, Afternoon, and Streak are scheduled at intentional times,
        # so they bypass quiet hours check
        if category in ["daily12", "weekly_recap", "afternoon", "streak"]:
            return True

        # 5. Check quiet hours for breaking/system/worth_your_time and general notifications
        if SmartNotificationService._is_in_quiet_hours(current_time, user.quiet_hours_start, user.quiet_hours_end):
            logger.info(f"Silencing push for {user.id} due to quiet hours.")
            return False

        if category in ["breaking", "worth_your_time", "system"]:
            return True

        # 6. Check throttling for followed topics/general (2 hours between general pushes)
        if user.last_push_sent_at:
            delta = current_time - user.last_push_sent_at
            if delta.total_seconds() < 7200:  # 2 hours
                logger.info(f"Silencing push for {user.id} due to throttling (last push {delta.total_seconds() / 60:.1f} mins ago).")
                return False

        return True

    @staticmethod
    def dispatch_notification(
        db: Session,
        user_id: int,
        notification: NotificationCreate,
    ) -> Notification:
        # Fetch user
        user = db.query(User).filter(User.id == user_id).first()
        if not user:
            raise ValueError(f"User {user_id} not found")

        current_time = datetime.now(timezone.utc)
        
        # Decide if we send a push
        send_push = SmartNotificationService._should_send_push(user, notification.category, current_time)
        notification.is_push = send_push

        # Create notification via the central dispatcher
        db_notification = NotificationService.dispatch(
            db=db, 
            user_id=user_id, 
            notification=notification,
            send_push=send_push
        )

        if send_push:
            # Update user's last push sent time
            user.last_push_sent_at = current_time
            db.commit()

        return db_notification
