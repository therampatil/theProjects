"""Nez user-facing backend.

Handles auth, profiles, preferences, feed ranking, interactions, and insights.
Articles are read from a shared database populated by a separate news backend.
"""

import logging
import json
import firebase_admin
from firebase_admin import credentials

from fastapi import FastAPI

from app.api.routes import feed, articles, users, interactions, followed_stories, admin, headlines, notifications, chat, analysis, perspect, daily, ingestion, game
from app.api.routes import auth
from app.core.database import engine, Base
from app.core.migrations import run_migrations

# Import all user-DB models so Base.metadata knows about them
from app.models import user, interaction, bookmark, debate_vote  # noqa: F401
from app.models import user_preference, followed_story, notification, user_dashboard_widget, centralized_content  # noqa: F401
from app.models import perspect_swap  # noqa: F401

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s — %(message)s",
)
logger = logging.getLogger(__name__)

# ── DB setup ──────────────────────────────────────────────────────────────────
Base.metadata.create_all(bind=engine)
run_migrations()

from contextlib import asynccontextmanager
from app.services.scheduler_service import start_scheduler, shutdown_scheduler
from app.core.config import settings

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    try:
        from app.services.fcm_service import FCMService
        FCMService.initialize()
    except Exception as e:
        logger.error(f"Failed to initialize Firebase Admin: {e}")
        
    start_scheduler()
    yield
    # Shutdown
    shutdown_scheduler()

# ── FastAPI app ───────────────────────────────────────────────────────────────
app = FastAPI(title="Nez API", version="0.3.0", lifespan=lifespan)

app.include_router(feed.router, prefix="/feed", tags=["Feed"])
app.include_router(articles.router, prefix="/articles", tags=["Articles"])
app.include_router(analysis.router, prefix="/articles", tags=["Analysis"])
app.include_router(headlines.router, prefix="/headlines", tags=["Headlines"])
app.include_router(users.router, prefix="/users", tags=["Users"])
app.include_router(interactions.router, prefix="/interactions", tags=["Interactions"])
app.include_router(chat.router, prefix="/chat", tags=["Chat"])
app.include_router(perspect.router, prefix="/perspect", tags=["Perspect"])
app.include_router(daily.router, prefix="/daily", tags=["Daily"])
app.include_router(ingestion.router, prefix="/ingestion", tags=["Ingestion"])
app.include_router(followed_stories.router, prefix="/followed-stories", tags=["Followed Stories"])
app.include_router(notifications.router, tags=["Notifications"])
app.include_router(admin.router, prefix="/admin", tags=["Admin"])
app.include_router(auth.router, prefix="/auth", tags=["Auth"])
app.include_router(game.router, prefix="/game", tags=["Game"])


@app.get("/")
def root():
    return {"message": "Nez API is running", "version": "0.3.0"}

