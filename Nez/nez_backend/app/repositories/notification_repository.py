from sqlalchemy.orm import Session
from sqlalchemy import desc
from typing import List, Optional
from app.models.notification import Notification, FCMToken
from app.schemas.notification import NotificationCreate


class NotificationRepository:
    @staticmethod
    def create_notification(db: Session, user_id: int, notification: NotificationCreate) -> Notification:
        db_notification = Notification(
            user_id=user_id,
            type=notification.type,
            title=notification.title,
            body=notification.body,
            image_url=notification.image_url,
            deep_link=notification.deep_link,
            priority=notification.priority,
            category=notification.category,
            is_push=notification.is_push,
            metadata_payload=notification.metadata_payload,
            scheduled_at=notification.scheduled_at,
        )
        db.add(db_notification)
        db.commit()
        db.refresh(db_notification)
        return db_notification

    @staticmethod
    def get_user_notifications(
        db: Session, 
        user_id: int, 
        limit: int = 50,
        offset: int = 0,
        unread_only: bool = False
    ) -> List[Notification]:
        query = db.query(Notification).filter(Notification.user_id == user_id)
        if unread_only:
            query = query.filter(Notification.is_read == False)
        return query.order_by(desc(Notification.created_at)).offset(offset).limit(limit).all()

    @staticmethod
    def get_notification_by_id(db: Session, notification_id: int, user_id: int) -> Optional[Notification]:
        return db.query(Notification).filter(
            Notification.id == notification_id,
            Notification.user_id == user_id
        ).first()

    @staticmethod
    def mark_as_read(db: Session, notification_id: int, user_id: int) -> Optional[Notification]:
        notification = NotificationRepository.get_notification_by_id(db, notification_id, user_id)
        if notification:
            notification.is_read = True
            db.commit()
            db.refresh(notification)
        return notification

    @staticmethod
    def mark_all_as_read(db: Session, user_id: int) -> int:
        count = db.query(Notification).filter(
            Notification.user_id == user_id,
            Notification.is_read == False
        ).update({"is_read": True})
        db.commit()
        return count

    @staticmethod
    def delete_notification(db: Session, notification_id: int, user_id: int) -> bool:
        notification = NotificationRepository.get_notification_by_id(db, notification_id, user_id)
        if notification:
            db.delete(notification)
            db.commit()
            return True
        return False

    @staticmethod
    def clear_all(db: Session, user_id: int) -> int:
        count = db.query(Notification).filter(Notification.user_id == user_id).delete()
        db.commit()
        return count

    @staticmethod
    def get_unread_count(db: Session, user_id: int) -> int:
        return db.query(Notification).filter(
            Notification.user_id == user_id,
            Notification.is_read == False
        ).count()


class FCMTokenRepository:
    @staticmethod
    def upsert_token(db: Session, user_id: int, token: str, device_id: Optional[str] = None) -> FCMToken:
        # Check by token first
        existing = db.query(FCMToken).filter(FCMToken.token == token).first()
        if existing:
            existing.user_id = user_id
            if device_id:
                existing.device_id = device_id
            db.commit()
            db.refresh(existing)
            return existing

        # If device_id provided, update existing token row for this device to prevent duplicate active tokens
        if device_id:
            existing_dev = db.query(FCMToken).filter(
                FCMToken.user_id == user_id,
                FCMToken.device_id == device_id
            ).first()
            if existing_dev:
                existing_dev.token = token
                db.commit()
                db.refresh(existing_dev)
                return existing_dev
        
        new_token = FCMToken(user_id=user_id, token=token, device_id=device_id)
        db.add(new_token)
        db.commit()
        db.refresh(new_token)
        return new_token

    @staticmethod
    def get_user_tokens(db: Session, user_id: int) -> List[FCMToken]:
        return db.query(FCMToken).filter(FCMToken.user_id == user_id).all()

    @staticmethod
    def delete_token(db: Session, token: str) -> bool:
        fcm_token = db.query(FCMToken).filter(FCMToken.token == token).first()
        if fcm_token:
            db.delete(fcm_token)
            db.commit()
            return True
        return False
