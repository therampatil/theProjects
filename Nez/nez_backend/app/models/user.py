from sqlalchemy import Column, Integer, String, DateTime, Boolean
from sqlalchemy.sql import func
from app.core.database import Base


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    hashed_password = Column(String, nullable=True)  # Nullable for OAuth accounts
    auth_provider = Column(String, nullable=False, default="local")  # 'local', 'google'
    provider_id = Column(String, nullable=True)      # e.g., Google Sub ID
    username = Column(String, nullable=True)         # display name, optional
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # ── Email verification ────────────────────────────────────
    # Google/OAuth users are auto-verified; manual signup users start unverified.
    is_email_verified = Column(Boolean, nullable=False, server_default="false", default=False)
    email_verification_token = Column(String, nullable=True, unique=True, index=True)

    # ── Additional preferences ─────────────────────────────────
    goal = Column(String, nullable=True)  # What user wants to achieve
    field_of_interest = Column(String, nullable=True)  # Field they're interested in
    
    # ── Notification settings ──────────────────────────────────
    quiet_hours_start = Column(String, nullable=False, default="22:00", server_default="22:00")
    quiet_hours_end = Column(String, nullable=False, default="08:00", server_default="08:00")
    last_push_sent_at = Column(DateTime(timezone=True), nullable=True)

    # ── Notification preferences ──────────────────────────────
    notif_morning = Column(Boolean, nullable=False, default=True, server_default="true")
    notif_afternoon = Column(Boolean, nullable=False, default=True, server_default="true")
    notif_streak = Column(Boolean, nullable=False, default=True, server_default="true")
    notif_weekly = Column(Boolean, nullable=False, default=True, server_default="true")
    notif_followed = Column(Boolean, nullable=False, default=True, server_default="true")
