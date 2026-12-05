import logging
import urllib.request
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from sqlalchemy.orm import Session
from app.core.database import SessionLocal
from app.core.config import settings
from app.models.user import User
from app.schemas.notification import NotificationCreate
from app.services.smart_notification_service import SmartNotificationService
from app.services.notification_trigger_service import NotificationTriggerService

logger = logging.getLogger(__name__)

scheduler = AsyncIOScheduler()

from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from sqlalchemy import text
from app.models.interaction import Interaction

# Advisory lock IDs for multi-worker deduplication
LOCK_MORNING_GREETING = 100001
LOCK_AFTERNOON_CHECKIN = 100002
LOCK_WEEKLY_RECAP = 100003
LOCK_STREAK_REMINDER = 100004
LOCK_FREQUENT_INGESTION = 100005
LOCK_PERIODIC_INGESTION = 100006
LOCK_DAILY_INGESTION = 100007


@contextmanager
def job_lock(db: Session, lock_id: int, job_name: str):
    """PostgreSQL advisory lock context manager to guarantee single-worker execution.
    
    When running multi-worker setups (e.g. Gunicorn with multiple workers or rolling deploys),
    this ensures only one worker executes any given scheduled job or ingestion pipeline.
    """
    acquired = False
    try:
        bind = db.get_bind()
        if bind.dialect.name == "postgresql":
            result = db.execute(text("SELECT pg_try_advisory_lock(:id)"), {"id": lock_id}).scalar()
            if not result:
                logger.info("[scheduler] Job %s is already running on another worker. Skipping.", job_name)
                yield False
                return
            acquired = True
        yield True
    finally:
        if acquired:
            try:
                db.execute(text("SELECT pg_advisory_unlock(:id)"), {"id": lock_id})
                db.commit()
            except Exception as exc:
                logger.warning("[scheduler] Failed to release lock %s for job %s: %s", lock_id, job_name, exc)


def send_daily_12_job():
    """Morning greeting — 6:00 AM daily"""
    logger.info("Running Daily 12 (Morning Greeting) Job...")
    with SessionLocal() as db:
        with job_lock(db, LOCK_MORNING_GREETING, "morning_greeting") as acquired:
            if not acquired:
                return
            # Only fetch users who opted into morning notifications
            users = db.query(User).filter(User.notif_morning == True).all()
            for user in users:
                try:
                    NotificationTriggerService.trigger_daily_12(db, user)
                except Exception as e:
                    logger.error(f"Error sending Daily 12 to user {user.id}: {e}")


def send_afternoon_checkin_job():
    """Afternoon check-in — 1:00 PM daily"""
    logger.info("Running Afternoon Check-in Job...")
    with SessionLocal() as db:
        with job_lock(db, LOCK_AFTERNOON_CHECKIN, "afternoon_checkin") as acquired:
            if not acquired:
                return
            # Only fetch users who opted into afternoon notifications
            users = db.query(User).filter(User.notif_afternoon == True).all()
            for user in users:
                try:
                    NotificationTriggerService.trigger_afternoon_checkin(db, user)
                except Exception as e:
                    logger.error(f"Error sending Afternoon Check-in to user {user.id}: {e}")


def send_weekly_recap_job():
    """Weekly recap — Sunday 8:00 PM"""
    logger.info("Running Weekly Recap Job...")
    with SessionLocal() as db:
        with job_lock(db, LOCK_WEEKLY_RECAP, "weekly_recap") as acquired:
            if not acquired:
                return
            # Only fetch users who opted into weekly notifications
            users = db.query(User).filter(User.notif_weekly == True).all()
            for user in users:
                try:
                    NotificationTriggerService.trigger_weekly_recap(db, user)
                except Exception as e:
                    logger.error(f"Error sending Weekly Recap to user {user.id}: {e}")


def send_streak_reminder_job():
    """Streak reminder — 9:00 PM daily (only if user has an active streak and hasn't read today)"""
    logger.info("Running Streak Reminder Job...")
    with SessionLocal() as db:
        with job_lock(db, LOCK_STREAK_REMINDER, "streak_reminder") as acquired:
            if not acquired:
                return
            # Only fetch users who opted into streak notifications
            users = db.query(User).filter(User.notif_streak == True).all()
            now = datetime.now(timezone.utc)
            today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
            start_date = today_start - timedelta(days=34)
            
            for user in users:
                try:
                    # Fetch recent reads for the user
                    all_reads = (
                        db.query(Interaction)
                        .filter(
                            Interaction.user_id == user.id,
                            Interaction.interaction_type.in_(["read", "view"]),
                            Interaction.created_at >= start_date
                        )
                        .all()
                    )
                    
                    streak_grid = []
                    for i in range(34, -1, -1):
                        day_start = today_start - timedelta(days=i)
                        day_end = day_start + timedelta(days=1)
                        read_that_day = any(
                            r.created_at and day_start <= r.created_at.replace(tzinfo=timezone.utc) < day_end
                            for r in all_reads
                        )
                        streak_grid.append(read_that_day)
                        
                    read_today = streak_grid[34]
                    
                    streak_yesterday = 0
                    for i in range(33, -1, -1):
                        if streak_grid[i]:
                            streak_yesterday += 1
                        else:
                            break
                    
                    if streak_yesterday > 0 and not read_today:
                        NotificationTriggerService.trigger_streak_reminder(db, user.id, streak_yesterday)
                except Exception as e:
                    logger.error(f"Error sending streak reminder to user {user.id}: {e}")


def _locked_frequent_ingestion():
    with SessionLocal() as db:
        with job_lock(db, LOCK_FREQUENT_INGESTION, "frequent_ingestion") as acquired:
            if acquired:
                run_frequent_ingestion()


def _locked_periodic_ingestion():
    with SessionLocal() as db:
        with job_lock(db, LOCK_PERIODIC_INGESTION, "periodic_ingestion") as acquired:
            if acquired:
                run_periodic_ingestion()


def _locked_daily_ingestion():
    with SessionLocal() as db:
        with job_lock(db, LOCK_DAILY_INGESTION, "daily_ingestion") as acquired:
            if acquired:
                run_daily_ingestion()


from app.ingestion.scheduler import (
    run_frequent_ingestion,
    run_periodic_ingestion,
    run_daily_ingestion,
    run_all_ingestion_now,
)

def start_scheduler():
    # ── Keep-alive: prevent Render free tier from spinning down ────────────────
    # Render free tier shuts down after 15 min of inactivity. This kills the
    # scheduler and all automated notifications stop. A self-ping every 14 min
    # keeps the server alive so that scheduled notifications actually fire.
    scheduler.add_job(_keep_alive_ping, 'interval', minutes=14, id='keep_alive')

    # Run Daily 12 every morning at 6:00 AM IST (0:30 UTC)
    scheduler.add_job(send_daily_12_job, 'cron', hour=0, minute=30, id='morning_greeting')

    # Run Afternoon Check-in every day at 1:00 PM IST (7:30 UTC)
    scheduler.add_job(send_afternoon_checkin_job, 'cron', hour=7, minute=30, id='afternoon_checkin')

    # Run Weekly Recap every Sunday at 8:00 PM IST (14:30 UTC)
    scheduler.add_job(send_weekly_recap_job, 'cron', day_of_week='sun', hour=14, minute=30, id='weekly_recap')
    
    # Run Streak Reminder every evening at 9:00 PM IST (15:30 UTC)
    scheduler.add_job(send_streak_reminder_job, 'cron', hour=15, minute=30, id='streak_reminder')

    # ── Ingestion Pipeline Jobs (locked to prevent duplicate multi-worker runs) ─
    scheduler.add_job(_locked_frequent_ingestion, 'interval', minutes=10)
    scheduler.add_job(_locked_periodic_ingestion, 'interval', minutes=30)
    scheduler.add_job(_locked_daily_ingestion, 'cron', hour=4, minute=0)

    # Only run initial seed ingestion if no recent content exists.
    # This avoids burning CPU on every server restart (common on free tier).
    scheduler.add_job(_conditional_initial_ingestion)

    scheduler.start()
    logger.info("Started Notification & Ingestion Scheduler.")


def _conditional_initial_ingestion():
    """Run full ingestion only if no content was fetched in the last hour."""
    from datetime import datetime, timedelta
    from app.models.centralized_content import CentralizedContent

    with SessionLocal() as db:
        cutoff = datetime.utcnow() - timedelta(hours=1)
        recent = db.query(CentralizedContent).filter(
            CentralizedContent.fetched_at >= cutoff
        ).first()

        if recent:
            logger.info("Skipping initial ingestion — recent content found (fetched_at=%s)", recent.fetched_at)
            return

    logger.info("No recent content found — running full initial ingestion.")
    run_all_ingestion_now()


def _keep_alive_ping():
    """Ping our own server to prevent Render free tier from sleeping.

    Render free-tier servers spin down after 15 minutes of inactivity,
    which kills the APScheduler and stops all automated notifications.
    This runs every 14 minutes to keep the process alive.
    """
    url = settings.APP_BASE_URL.rstrip("/") + "/"
    try:
        req = urllib.request.Request(url, method="GET")
        with urllib.request.urlopen(req, timeout=10) as resp:
            logger.info("[keep_alive] Pinged %s — status %s", url, resp.status)
    except Exception as e:
        logger.warning("[keep_alive] Ping failed: %s", e)


def shutdown_scheduler():
    scheduler.shutdown()
    logger.info("Shut down Notification Scheduler.")
