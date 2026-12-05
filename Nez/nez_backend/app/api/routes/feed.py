"""Personalised feed endpoint.

Reads user preferences from the user DB, fetches articles from the news DB,
and ranks them using recency + preference scores.
"""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import List, Optional

from app.api.deps import get_db, get_news_db, get_current_user
from app.models.user import User
from app.models.the_divide import TheDivide
from app.models.debate_vote import DebateVote
from app.models.headline import NewsHeadline
from app.models.maharashtra_headline import MaharashtraHeadline
from app.models.notification import Notification
from app.services.feed_service import get_feed as service_get_feed
from app.schemas.feed_schema import FeedResponse
from app.schemas.daily_elements_schema import TheDivideResponse, DebateVoteRequest
from app.schemas.headline_schema import NewsHeadlineResponse
from sqlalchemy import desc, func
from fastapi import HTTPException, Query
from pydantic import BaseModel

router = APIRouter()


# ── Unified Home Screen Response ─────────────────────────────────────────────

class HomeScreenResponse(BaseModel):
    """Single-payload response for the home screen — eliminates multiple round-trips."""
    headlines: List[NewsHeadlineResponse]
    divide: Optional[TheDivideResponse] = None
    unread_count: int = 0

    class Config:
        from_attributes = True


@router.get("/home", response_model=HomeScreenResponse)
def get_home_screen(
    category: Optional[str] = Query(None, description="Optional category filter (e.g. maharashtra)"),
    current_user: User = Depends(get_current_user),
    user_db: Session = Depends(get_db),
    news_db: Session = Depends(get_news_db),
):
    """Unified home screen endpoint — returns headlines, divide, and unread
    count in a single response to avoid multiple round-trips."""

    # 1. Headlines (latest 12, strictly newest published first)
    if category and category.strip().lower() == "maharashtra":
        headlines = (
            news_db.query(MaharashtraHeadline)
            .order_by(func.coalesce(MaharashtraHeadline.published_at, MaharashtraHeadline.created_at).desc())
            .limit(12)
            .all()
        )
    else:
        headlines = (
            news_db.query(NewsHeadline)
            .order_by(func.coalesce(NewsHeadline.published_at, NewsHeadline.created_at).desc())
            .limit(12)
            .all()
        )

    # 2. The Divide (latest)
    divide_response = None
    latest_divide = news_db.query(TheDivide).order_by(desc(TheDivide.topic_date)).first()
    if latest_divide:
        vote = user_db.query(DebateVote).filter(
            DebateVote.user_id == current_user.id,
            DebateVote.divide_id == latest_divide.id
        ).first()
        divide_response = TheDivideResponse.model_validate(latest_divide)
        if vote:
            divide_response.user_stance = vote.stance

    # 3. Unread notification count
    unread_count = (
        user_db.query(Notification)
        .filter(
            Notification.user_id == current_user.id,
            Notification.is_read == False,
        )
        .count()
    )

    return HomeScreenResponse(
        headlines=headlines,
        divide=divide_response,
        unread_count=unread_count,
    )


@router.get("/", response_model=FeedResponse)
def get_feed(
    limit: int = 20,
    current_user: User = Depends(get_current_user),
    user_db: Session = Depends(get_db),
    news_db: Session = Depends(get_news_db),
):
    """Get personalised feed for the authenticated user."""
    articles = service_get_feed(
        user_db=user_db,
        news_db=news_db,
        user_id=current_user.id,
        limit=limit,
    )
    return FeedResponse(articles=articles, count=len(articles))

@router.get("/divide/latest", response_model=TheDivideResponse)
def get_latest_divide(
    current_user: User = Depends(get_current_user),
    user_db: Session = Depends(get_db),
    news_db: Session = Depends(get_news_db),
):
    """Get the latest divide topic from the news database."""
    latest_divide = news_db.query(TheDivide).order_by(desc(TheDivide.topic_date)).first()
    if not latest_divide:
        raise HTTPException(status_code=404, detail="No divide topic found")
    
    # Check if user has voted
    vote = user_db.query(DebateVote).filter(
        DebateVote.user_id == current_user.id,
        DebateVote.divide_id == latest_divide.id
    ).first()
    
    response = TheDivideResponse.model_validate(latest_divide)
    if vote:
        response.user_stance = vote.stance
        
    return response

@router.post("/divide/{divide_id}/vote")
def submit_divide_vote(
    divide_id: int,
    payload: DebateVoteRequest,
    current_user: User = Depends(get_current_user),
    user_db: Session = Depends(get_db),
    news_db: Session = Depends(get_news_db),
):
    """Submit or update a vote for a specific divide topic."""
    if payload.stance not in ["for", "against"]:
        raise HTTPException(status_code=400, detail="Invalid stance. Must be 'for' or 'against'")
        
    # Check if we already voted
    existing_vote = user_db.query(DebateVote).filter(
        DebateVote.user_id == current_user.id,
        DebateVote.divide_id == divide_id
    ).first()
    
    old_stance = None
    if existing_vote:
        old_stance = existing_vote.stance
        if old_stance == payload.stance:
            return {"status": "ok", "message": "Already voted this stance"}
        existing_vote.stance = payload.stance
    else:
        new_vote = DebateVote(user_id=current_user.id, divide_id=divide_id, stance=payload.stance)
        user_db.add(new_vote)
        
    user_db.commit()
    
    # Optional: Update global constraints
    try:
        divide_record = news_db.query(TheDivide).filter(TheDivide.id == divide_id).first()
        if divide_record:
            if payload.stance == "for":
                divide_record.vote_for_count += 1
                if old_stance == "against":
                    divide_record.vote_against_count = max(0, divide_record.vote_against_count - 1)
            else:
                divide_record.vote_against_count += 1
                if old_stance == "for":
                    divide_record.vote_for_count = max(0, divide_record.vote_for_count - 1)
            news_db.commit()
    except Exception as e:
        news_db.rollback()
        # Non-fatal if news DB is read-only
        pass
        
    return {"status": "ok", "message": "Vote recorded"}


