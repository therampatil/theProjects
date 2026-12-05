from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.models.user_preference import UserPreference
from app.schemas.daily_schema import (
    DailyEditionResponse,
    TopicCategoryResponse,
    UpdateDailyTopicsPayload,
)
from app.schemas.daily_widget_schema import (
    UserDashboardResponse,
    UpdateDashboardLayoutPayload,
)
from app.schemas.daily_widget_content_schema import (
    WeatherAqiResponse,
    MarketTickersResponse,
    StartupDealsResponse,
    UpscQuizResponse,
    UpscDailyResponse,
    DailyQuizResponse,
    DailyQuoteResponse,
    SportsScoreResponse,
    JobAlertsResponse,
    AllWidgetsContentResponse,
)
from app.services.daily_service import (
    build_daily_edition,
    get_all_topics,
)
from app.services.daily_widget_service import (
    get_user_dashboard,
    sync_user_dashboard,
    apply_dashboard_template,
)
from app.services.daily_widget_content_service import (
    get_live_weather_aqi,
    get_live_market_tickers,
    get_startup_funding_deals,
    get_daily_upsc_quiz,
    get_daily_upsc_notes,
    get_daily_5_quiz,
    get_daily_quote,
    get_sports_scores,
    get_job_hiring_alerts,
    get_all_widgets_content,
)

router = APIRouter()


@router.get("/edition", response_model=DailyEditionResponse)
def get_daily_edition(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Fetch the personalized Nez Daily newspaper edition for the authenticated user.
    """
    return build_daily_edition(user=user, db=db)


@router.get("/dashboard", response_model=UserDashboardResponse)
def get_dashboard_layout(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Fetch user's saved widget dashboard layout from Supabase DB.
    """
    return get_user_dashboard(user=user, db=db)


@router.put("/dashboard", response_model=UserDashboardResponse)
def update_dashboard_layout(
    payload: UpdateDashboardLayoutPayload,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Save and sync user's widget dashboard layout (reordering, adding, removing widgets).
    """
    return sync_user_dashboard(user=user, widgets=payload.widgets, db=db)


@router.post("/dashboard/template/{template_id}", response_model=UserDashboardResponse)
def apply_template_route(
    template_id: str,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Apply a persona profile template (general_reader, student_aspirant, software_engineer, investor_trader, startup_founder).
    """
    apply_dashboard_template(user=user, template_id=template_id, db=db)
    return get_user_dashboard(user=user, db=db)


# ── Specialized Widget Data Content APIs ──────────────────────────────────────

@router.get("/widgets/all", response_model=AllWidgetsContentResponse)
def get_all_widgets_data(lat: float = None, lon: float = None, city: str = None):
    """
    Consolidated live data payload for all specialized widgets in 1 roundtrip.
    """
    return get_all_widgets_content(lat=lat, lon=lon, city=city)


@router.get("/widgets/weather", response_model=WeatherAqiResponse)
def get_weather_data(lat: float = None, lon: float = None, city: str = "New Delhi"):
    """
    Live Weather & Air Quality Index (AQI) payload.
    """
    return get_live_weather_aqi(lat=lat, lon=lon, city=city)


@router.get("/widgets/markets", response_model=MarketTickersResponse)
def get_market_tickers():
    """
    Live financial market tickers (NIFTY 50, SENSEX, Gold, Silver, Crypto).
    """
    return get_live_market_tickers()


@router.get("/widgets/startups", response_model=StartupDealsResponse)
def get_startup_deals():
    """
    Venture capital funding deals and startup news.
    """
    return get_startup_funding_deals()


@router.get("/widgets/upsc-quiz", response_model=UpscQuizResponse)
def get_upsc_quiz():
    """
    Daily UPSC Civil Services practice MCQ quiz.
    """
    return get_daily_upsc_quiz()


@router.get("/widgets/upsc-notes", response_model=UpscDailyResponse)
def get_upsc_notes():
    """
    Daily UPSC Civil Services GS notes, Prelims pointers, and Mains analytical breakdown.
    """
    return get_daily_upsc_notes()


@router.get("/widgets/daily-quiz", response_model=DailyQuizResponse)
def get_daily_quiz():
    """
    Daily General Knowledge 5-question interactive quiz.
    """
    return get_daily_5_quiz()




@router.get("/widgets/quote", response_model=DailyQuoteResponse)
def get_quote_of_the_day():
    """
    Daily Spark motivational quote of the day.
    """
    return get_daily_quote()


@router.get("/widgets/sports", response_model=SportsScoreResponse)
def get_sports_score():
    """
    Live sports and cricket scores update.
    """
    return get_sports_scores()


@router.get("/widgets/jobs", response_model=JobAlertsResponse)
def get_job_alerts():
    """
    Tech hiring and career alerts.
    """
    return get_job_hiring_alerts()


@router.get("/topics", response_model=List[TopicCategoryResponse])
def list_daily_topics():
    """
    Return all 31+ topic categories available for user personalization.
    """
    return get_all_topics()


@router.put("/topics", response_model=List[str])
def update_daily_topics(
    payload: UpdateDailyTopicsPayload,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Replace the user's active topic categories for their Nez Daily edition.
    """
    # Remove existing preferences
    db.query(UserPreference).filter(UserPreference.user_id == user.id).delete()

    # Re-add selected categories with default positive weight
    for topic in payload.topics:
        pref = UserPreference(
            user_id=user.id,
            source=topic,
            weight=10.0,
            interaction_count=0,
        )
        db.add(pref)

    db.commit()
    return payload.topics


@router.post("/refresh", response_model=DailyEditionResponse)
def refresh_daily_edition(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Force a re-curation of today's Nez Daily edition.
    """
    return build_daily_edition(user=user, db=db)
