from datetime import datetime, timedelta, timezone
from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.bookmark import Bookmark
from app.models.interaction import Interaction
from app.models.news_article import NewsArticle
from app.models.maharashtra_article import MaharashtraArticle
from app.models.user import User
from app.models.user_preference import UserPreference
from app.schemas.user_schema import (
    UserResponse,
    UpdateProfilePayload,
    PreferencesPayload,
    PreferencesResponse,
    Preferences2Payload,
    Preferences2Response,
    QuietHoursPayload,
    QuietHoursResponse,
    InsightsResponse,
    CategoryStat,
    NotifPrefsPayload,
    NotifPrefsResponse,
)
from app.schemas.article_schema import NewsArticleResponse
from app.core.constants.ranking import CATEGORY_WEIGHT_MAX
from app.core.database import NewsSessionLocal

router = APIRouter()


@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_user)):
    """Return the currently authenticated user's profile."""
    return current_user


@router.patch("/me", response_model=UserResponse)
def update_me(
    payload: UpdateProfilePayload,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update the authenticated user's display name (username)."""
    if payload.username is not None:
        current_user.username = payload.username.strip() or None
        db.add(current_user)
        db.commit()
        db.refresh(current_user)
    return current_user


@router.get("/me/preferences", response_model=PreferencesResponse)
def get_preferences(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return the authenticated user's explicit category preferences."""
    prefs = (
        db.query(UserPreference)
        .filter(UserPreference.user_id == current_user.id)
        .all()
    )
    return PreferencesResponse(categories=[p.source for p in prefs])


@router.put("/me/preferences", response_model=PreferencesResponse)
def update_preferences(
    payload: PreferencesPayload,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Replace the user's explicit category preferences.
    Each selected category gets a high baseline weight so the feed
    immediately reflects the user's stated interests.
    """
    # Delete all existing explicit preferences for this user
    db.query(UserPreference).filter(
        UserPreference.user_id == current_user.id
    ).delete()

    # Re-insert one row per selected category with a strong baseline weight
    INITIAL_PREFERENCE_WEIGHT = CATEGORY_WEIGHT_MAX * 0.6  # 60 % of max
    for category in payload.categories:
        pref = UserPreference(
            user_id=current_user.id,
            source=category,
            weight=INITIAL_PREFERENCE_WEIGHT,
            interaction_count=0,
        )
        db.add(pref)

    db.commit()
    return PreferencesResponse(categories=payload.categories)


@router.get("/me/preferences2", response_model=Preferences2Response)
def get_preferences2(
    current_user: User = Depends(get_current_user),
):
    """Return the authenticated user's additional preferences."""
    return Preferences2Response(
        goal=current_user.goal or "",
        field_of_interest=current_user.field_of_interest or "",
    )


@router.put("/me/preferences2", response_model=Preferences2Response)
def update_preferences2(
    payload: Preferences2Payload,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update the user's goal and field of interest."""
    current_user.goal = payload.goal
    current_user.field_of_interest = payload.field_of_interest
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return Preferences2Response(
        goal=current_user.goal,
        field_of_interest=current_user.field_of_interest,
    )


@router.get("/me/quiet-hours", response_model=QuietHoursResponse)
def get_quiet_hours(
    current_user: User = Depends(get_current_user),
):
    """Return the authenticated user's quiet hours."""
    return QuietHoursResponse(
        quiet_hours_start=current_user.quiet_hours_start,
        quiet_hours_end=current_user.quiet_hours_end,
    )

@router.patch("/me/quiet-hours", response_model=QuietHoursResponse)
def update_quiet_hours(
    payload: QuietHoursPayload,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update the user's quiet hours."""
    current_user.quiet_hours_start = payload.quiet_hours_start
    current_user.quiet_hours_end = payload.quiet_hours_end
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return QuietHoursResponse(
        quiet_hours_start=current_user.quiet_hours_start,
        quiet_hours_end=current_user.quiet_hours_end,
    )

# ── Notification Preferences ───────────────────────────────────────────────

@router.get("/me/notif-prefs", response_model=NotifPrefsResponse)
def get_notif_prefs(
    current_user: User = Depends(get_current_user),
):
    """Return the authenticated user's notification preferences."""
    return NotifPrefsResponse(
        notif_morning=current_user.notif_morning,
        notif_afternoon=current_user.notif_afternoon,
        notif_streak=current_user.notif_streak,
        notif_weekly=current_user.notif_weekly,
        notif_followed=current_user.notif_followed,
    )

@router.patch("/me/notif-prefs", response_model=NotifPrefsResponse)
def update_notif_prefs(
    payload: NotifPrefsPayload,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update the user's notification preferences (partial update)."""
    if payload.notif_morning is not None:
        current_user.notif_morning = payload.notif_morning
    if payload.notif_afternoon is not None:
        current_user.notif_afternoon = payload.notif_afternoon
    if payload.notif_streak is not None:
        current_user.notif_streak = payload.notif_streak
    if payload.notif_weekly is not None:
        current_user.notif_weekly = payload.notif_weekly
    if payload.notif_followed is not None:
        current_user.notif_followed = payload.notif_followed
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return NotifPrefsResponse(
        notif_morning=current_user.notif_morning,
        notif_afternoon=current_user.notif_afternoon,
        notif_streak=current_user.notif_streak,
        notif_weekly=current_user.notif_weekly,
        notif_followed=current_user.notif_followed,
    )

# ── Insights ────────────────────────────────────────────────────────────────

@router.get("/me/insights", response_model=InsightsResponse)
def get_insights(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return reading stats for the authenticated user (real data from interactions)."""
    uid = current_user.id
    now = datetime.now(timezone.utc)
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)

    # ── All "read" interactions for this user ────────────────
    all_reads = (
        db.query(Interaction)
        .filter(
            Interaction.user_id == uid,
            Interaction.interaction_type.in_(["read", "view"]),
        )
        .all()
    )

    total_articles_read = len(all_reads)
    total_read_seconds = sum(r.read_time or 0.0 for r in all_reads)

    # ── Time-filtered aggregates ─────────────────────────────
    week_start = today_start - timedelta(days=today_start.weekday())  # Monday

    this_week_seconds = sum(
        r.read_time or 0.0
        for r in all_reads
        if r.created_at and r.created_at.replace(tzinfo=timezone.utc) >= week_start
    )
    today_seconds = sum(
        r.read_time or 0.0
        for r in all_reads
        if r.created_at and r.created_at.replace(tzinfo=timezone.utc) >= today_start
    )

    # ── Weekly reads (Mon–Sun counts for the current week) ───
    weekly_reads = [0] * 7
    for r in all_reads:
        if r.created_at:
            ts = r.created_at.replace(tzinfo=timezone.utc)
            if week_start <= ts < week_start + timedelta(days=7):
                day_idx = ts.weekday()  # 0=Mon, 6=Sun
                weekly_reads[day_idx] += 1

    # ── Streak grid — last 35 days (oldest first) ────────────
    streak_grid: list[bool] = []
    for i in range(34, -1, -1):
        day_start = today_start - timedelta(days=i)
        day_end = day_start + timedelta(days=1)
        read_that_day = any(
            r.created_at
            and day_start <= r.created_at.replace(tzinfo=timezone.utc) < day_end
            for r in all_reads
        )
        streak_grid.append(read_that_day)

    # ── Current streak (consecutive days ending today) ───────
    current_streak = 0
    for i in range(34, -1, -1):
        if streak_grid[i]:
            current_streak += 1
        else:
            break

    # ── Longest streak ────────────────────────────────────────
    longest_streak = 0
    run = 0
    for active in streak_grid:
        if active:
            run += 1
            longest_streak = max(longest_streak, run)
        else:
            run = 0

    # ── Category breakdown (from denormalised article_category on interactions) ─
    cat_rows = (
        db.query(Interaction.article_category)
        .filter(Interaction.user_id == uid)
        .filter(Interaction.interaction_type.in_(["read", "view"]))
        .filter(Interaction.article_category.isnot(None))
        .all()
    )
    
    from collections import Counter
    cat_counts = Counter()
    for row in cat_rows:
        if row.article_category:
            for cat in row.article_category.split(","):
                cat_counts[cat.strip()] += 1
                
    total_cat = sum(cat_counts.values()) or 1
    top_categories = [
        CategoryStat(label=cat or "Other", count=cnt, pct=round(cnt / total_cat, 2))
        for cat, cnt in cat_counts.most_common(5)
    ]

    return InsightsResponse(
        total_articles_read=total_articles_read,
        current_streak=current_streak,
        longest_streak=longest_streak,
        total_read_seconds=total_read_seconds,
        this_week_read_seconds=this_week_seconds,
        today_read_seconds=today_seconds,
        weekly_reads=weekly_reads,
        streak_grid=streak_grid,
        top_categories=top_categories,
    )


@router.post("/me/insights/reset", status_code=status.HTTP_200_OK)
def reset_insights(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Clear all interaction and swap history for the user, resetting insights."""
    uid = current_user.id
    db.query(Interaction).filter(Interaction.user_id == uid).delete()
    
    # Import PerspectSwap here to avoid circular imports if needed, or import at top.
    from app.models.perspect_swap import PerspectSwap
    db.query(PerspectSwap).filter(PerspectSwap.user_id == uid).delete()
    
    db.commit()
    return {"detail": "Insights and swipe history have been reset."}


# ── Bookmarks ────────────────────────────────────────────────────────────────

@router.get("/me/bookmarks", response_model=List[NewsArticleResponse])
def list_bookmarks(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return all bookmarked articles for the authenticated user (full article objects)."""
    rows = (
        db.query(Bookmark)
        .filter(Bookmark.user_id == current_user.id)
        .order_by(Bookmark.created_at.desc())
        .all()
    )
    if not rows:
        return []

    article_ids = [r.article_id for r in rows]

    # Look up full article objects in the news DB
    news_db = NewsSessionLocal()
    try:
        articles = (
            news_db.query(NewsArticle)
            .filter(NewsArticle.id.in_(article_ids))
            .all()
        )
        found_ids = {a.id for a in articles}
        missing_ids = [aid for aid in article_ids if aid not in found_ids]
        if missing_ids:
            mah_articles = (
                news_db.query(MaharashtraArticle)
                .filter(MaharashtraArticle.id.in_(missing_ids))
                .all()
            )
            articles.extend(mah_articles)

        # Preserve bookmark order (most recently bookmarked first)
        order_map = {aid: i for i, aid in enumerate(article_ids)}
        articles.sort(key=lambda a: order_map.get(a.id, 9999))
        return articles
    finally:
        news_db.close()


@router.post("/me/bookmarks/{article_id}", status_code=status.HTTP_201_CREATED)
def add_bookmark(
    article_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Bookmark an article. Idempotent — returns 201 whether or not it already existed."""
    existing = (
        db.query(Bookmark)
        .filter(
            Bookmark.user_id == current_user.id,
            Bookmark.article_id == article_id,
        )
        .first()
    )
    if not existing:
        bookmark = Bookmark(user_id=current_user.id, article_id=article_id)
        db.add(bookmark)
        db.commit()
    return {"detail": "bookmarked", "article_id": article_id}


@router.delete("/me/bookmarks/{article_id}", status_code=status.HTTP_200_OK)
def remove_bookmark(
    article_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Remove a bookmark. Idempotent — 200 even if it didn't exist."""
    db.query(Bookmark).filter(
        Bookmark.user_id == current_user.id,
        Bookmark.article_id == article_id,
    ).delete()
    db.commit()
    return {"detail": "removed", "article_id": article_id}


@router.delete("/me", status_code=status.HTTP_200_OK)
def delete_me(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Permanently delete the authenticated user's account and all associated data."""
    uid = current_user.id
    # Remove bookmarks, interactions, preferences, then user
    db.query(Bookmark).filter(Bookmark.user_id == uid).delete()
    db.query(Interaction).filter(Interaction.user_id == uid).delete()
    db.query(UserPreference).filter(UserPreference.user_id == uid).delete()
    db.delete(current_user)
    db.commit()
    return {"detail": "Account deleted successfully."}
