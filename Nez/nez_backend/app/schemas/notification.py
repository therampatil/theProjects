from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional, Any, Dict

class NotificationBase(BaseModel):
    type: str = Field(..., description="Notification type: breaking_news, daily_12, followed_topic, perspective_update, poll_result, weekly_recap, streak_reminder, saved_story_update, system")
    title: str = Field(..., max_length=255)
    body: str
    article_id: Optional[int] = None
    image_url: Optional[str] = None
    deep_link: Optional[str] = None
    priority: str = Field("normal", description="Priority level")
    category: str = Field("general", description="FCM channel category")
    is_push: bool = Field(False, description="Whether this notification was sent as a push notification")
    metadata_payload: Optional[str] = Field(None, description="JSON string metadata")
    scheduled_at: Optional[datetime] = None

    def __init__(self, **data: Any):
        super().__init__(**data)
        if self.article_id and not self.deep_link:
            self.deep_link = f"/article/{self.article_id}"

class NotificationCreate(NotificationBase):
    pass


class NotificationResponse(NotificationBase):
    id: int
    user_id: int
    is_read: bool
    created_at: datetime

    class Config:
        from_attributes = True


class FCMTokenCreate(BaseModel):
    token: str = Field(..., max_length=1024)
    device_id: Optional[str] = Field(None, max_length=255)


class FCMTokenResponse(BaseModel):
    id: int
    user_id: int
    token: str
    device_id: Optional[str]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class PushNotificationPayload(BaseModel):
    title: str
    body: str
    data: Optional[dict] = None
