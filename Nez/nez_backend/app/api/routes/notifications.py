from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.notification import (
    NotificationResponse,
    NotificationCreate,
    FCMTokenCreate,
    FCMTokenResponse,
)
from app.repositories.notification_repository import NotificationRepository, FCMTokenRepository
from app.services.notification_service import NotificationService

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.post("/fcm-token", response_model=FCMTokenResponse, status_code=status.HTTP_201_CREATED)
def register_fcm_token(
    token_data: FCMTokenCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Register or update FCM token for push notifications"""
    token = FCMTokenRepository.upsert_token(
        db=db,
        user_id=current_user.id,
        token=token_data.token,
        device_id=token_data.device_id,
    )
    return token


@router.delete("/fcm-token/{token}")
def delete_fcm_token(
    token: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Delete FCM token (e.g., on logout)"""
    success = FCMTokenRepository.delete_token(db, token)
    if not success:
        raise HTTPException(status_code=404, detail="Token not found")
    return {"message": "Token deleted successfully"}


@router.get("/", response_model=List[NotificationResponse])
def get_notifications(
    limit: int = 50,
    offset: int = 0,
    unread_only: bool = False,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Get user's notifications"""
    notifications = NotificationRepository.get_user_notifications(
        db=db,
        user_id=current_user.id,
        limit=limit,
        offset=offset,
        unread_only=unread_only,
    )
    return notifications


@router.get("/unread-count")
def get_unread_count(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Get count of unread notifications"""
    count = NotificationRepository.get_unread_count(db, current_user.id)
    return {"unread_count": count}


@router.patch("/{notification_id}/read", response_model=NotificationResponse)
def mark_notification_as_read(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Mark a notification as read"""
    notification = NotificationRepository.mark_as_read(db, notification_id, current_user.id)
    if not notification:
        raise HTTPException(status_code=404, detail="Notification not found")
    return notification


@router.post("/mark-all-read")
def mark_all_notifications_as_read(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Mark all notifications as read"""
    count = NotificationRepository.mark_all_as_read(db, current_user.id)
    return {"message": f"Marked {count} notifications as read"}


@router.delete("/clear-all")
def clear_all_notifications(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Delete all notifications for user"""
    count = NotificationRepository.clear_all(db, current_user.id)
    return {"message": f"Deleted {count} notifications"}


@router.delete("/{notification_id}")
def delete_notification(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Delete a notification"""
    success = NotificationRepository.delete_notification(db, notification_id, current_user.id)
    if not success:
        raise HTTPException(status_code=404, detail="Notification not found")
    return {"message": "Notification deleted successfully"}


from app.services.smart_notification_service import SmartNotificationService

@router.post("/", response_model=NotificationResponse, status_code=status.HTTP_201_CREATED)
def create_notification(
    notification: NotificationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Create a notification using Smart Dispatcher (for testing/internal)"""
    return SmartNotificationService.dispatch_notification(
        db=db,
        user_id=current_user.id,
        notification=notification,
    )

@router.post("/trigger-breaking")
def trigger_breaking_news(
    title: str,
    body: str,
    article_id: int,
    db: Session = Depends(get_db),
    # In a real app, this should be protected by an admin dependency
):
    """Admin endpoint to trigger a breaking news push to ALL users"""
    users = db.query(User).all()
    count = 0
    for user in users:
        notification = NotificationCreate(
            type="breaking_news",
            title=title,
            body=body,
            article_id=article_id,
            deep_link=f"/article/{article_id}",
            category="breaking",
            is_push=True,
        )
        SmartNotificationService.dispatch_notification(db, user.id, notification)
        count += 1
    return {"message": f"Breaking news dispatched to {count} users"}

@router.post("/trigger-worth-your-time")
def trigger_worth_your_time(
    title: str,
    body: str,
    article_id: int,
    db: Session = Depends(get_db),
    # In a real app, this should be protected by an admin dependency
):
    """Admin endpoint to trigger a 'Worth Your Time' push to ALL users"""
    users = db.query(User).all()
    count = 0
    for user in users:
        notification = NotificationCreate(
            type="news",
            title=title,
            body=body,
            article_id=article_id,
            deep_link=f"/article/{article_id}",
            category="worth_your_time",
            is_push=True,
        )
        SmartNotificationService.dispatch_notification(db, user.id, notification)
        count += 1
    return {"message": f"Worth Your Time dispatched to {count} users"}

@router.post("/test-push")
def test_push(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Test endpoint to trigger a push notification to the calling user with a real news article link"""
    article_id = None
    title = "Test Push Notification 🚀"
    body = "This is a test push notification from Nez!"
    
    try:
        from app.models.news_article import NewsArticle
        from app.core.database import NewsSessionLocal
        news_db = NewsSessionLocal()
        latest = news_db.query(NewsArticle).order_by(NewsArticle.id.desc()).first()
        if latest:
            article_id = latest.id
            title = f"Breaking: {latest.title[:50]}..."
            body = (latest.overview[:100] + "...") if latest.overview else latest.title
        news_db.close()
    except Exception:
        pass

    deep_link = f"/article/{article_id}" if article_id else "/home"

    notification = NotificationCreate(
        type="breaking_news",
        title=title,
        body=body,
        article_id=article_id,
        deep_link=deep_link,
        category="breaking",
        is_push=True,
    )
    return SmartNotificationService.dispatch_notification(
        db=db,
        user_id=current_user.id,
        notification=notification,
    )
