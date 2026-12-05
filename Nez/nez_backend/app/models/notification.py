from sqlalchemy import Column, Integer, String, DateTime, Boolean, Text, ForeignKey
from sqlalchemy.sql import func
from app.core.database import Base


class Notification(Base):
    __tablename__ = "notifications"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    type = Column(String(50), nullable=False)  # breaking_news, daily_12, followed_topic, perspective_update, poll_result, weekly_recap, streak_reminder, saved_story_update, system
    title = Column(String(255), nullable=False)
    body = Column(Text, nullable=False)
    image_url = Column(String(512), nullable=True)
    deep_link = Column(String(512), nullable=True)
    priority = Column(String(50), nullable=False, default="normal", server_default="normal")
    is_read = Column(Boolean, default=False, nullable=False)
    category = Column(String(50), nullable=False, default="general", server_default="general")
    is_push = Column(Boolean, default=False, nullable=False, server_default="false")
    metadata_payload = Column(Text, nullable=True)  # JSON stored as Text
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    scheduled_at = Column(DateTime(timezone=True), nullable=True)


class FCMToken(Base):
    __tablename__ = "fcm_tokens"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    token = Column(String(1024), unique=True, nullable=False, index=True)
    device_id = Column(String(255), nullable=True)  # optional device identifier
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
