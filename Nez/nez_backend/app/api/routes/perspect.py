from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy.dialects.postgresql import insert
from typing import List

from app.api.deps import get_news_db, get_db, get_current_user
from app.models.perspect import PerspectCard
from app.models.perspect_swap import PerspectSwap
from app.models.user import User
from app.schemas.perspect_schema import PerspectCardResponse, PerspectSwipeRequest

router = APIRouter()

@router.get("/deck", response_model=List[PerspectCardResponse])
def get_perspect_deck(
    limit: int = 100,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    news_db: Session = Depends(get_news_db),
):
    """Get the full deck of Perspect cards, personalized based on swap history."""
    
    # 1. Fetch user's swap history
    swaps = db.query(PerspectSwap).filter(PerspectSwap.user_id == user.id).all()
    
    seen_ids = set()
    category_scores = {}
    
    for swap in swaps:
        seen_ids.add(swap.card_id)
        current_score = category_scores.get(swap.category, 0)
        
        if swap.card_id == -1 and not swap.liked:
            category_scores[swap.category] = current_score - 100
        elif swap.liked:
            category_scores[swap.category] = current_score + 2
        else:
            pass # skipping a card doesn't penalize category

    # 2. Fetch unseen cards from news DB
    query = news_db.query(PerspectCard)
    if seen_ids:
        query = query.filter(PerspectCard.id.notin_(seen_ids))
        
    # We fetch a larger pool to sort in Python
    unseen_cards = query.order_by(PerspectCard.created_at.desc()).limit(limit * 2).all()
    
    if not unseen_cards:
        return []
        
    # 3. Sort cards based on category score
    def get_score(card: PerspectCard) -> int:
        return category_scores.get(card.category, 0)
        
    unseen_cards.sort(key=get_score, reverse=True)
    
    return unseen_cards[:limit]


@router.get("/preferences")
def get_preferences(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get the user's liked and disliked categories."""
    swaps = db.query(PerspectSwap).filter(PerspectSwap.user_id == user.id).all()
    liked = set()
    disliked = set()
    for swap in swaps:
        if swap.card_id == -1 and not swap.liked:
            disliked.add(swap.category)
        elif swap.liked:
            liked.add(swap.category)
            
    # Clean up disliked if they subsequently liked it
    disliked = disliked - liked
    
    return {
        "interested": list(liked),
        "not_interested": list(disliked)
    }

@router.post("/dislike_category")
def dislike_category(
    req: PerspectSwipeRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Explicitly mark a category as disliked."""
    # check if a category dislike already exists
    existing = db.query(PerspectSwap).filter(
        PerspectSwap.user_id == user.id,
        PerspectSwap.card_id == -1,
        PerspectSwap.category == req.category
    ).first()
    
    if not existing:
        swap = PerspectSwap(
            user_id=user.id,
            card_id=-1,
            category=req.category,
            liked=False
        )
        db.add(swap)
        db.commit()
    
    return {"status": "ok"}

@router.post("/swipe")
def record_swipe(
    req: PerspectSwipeRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Record a user swipe. Upserts to handle re-swiping after undo."""
    # We can use a simple approach: delete if exists, then insert.
    # Or just standard SQLAlchemy logic for SQLite/Postgres compatibility.
    existing = db.query(PerspectSwap).filter(
        PerspectSwap.user_id == user.id,
        PerspectSwap.card_id == req.card_id
    ).first()
    
    if existing:
        existing.liked = req.liked
        existing.category = req.category
    else:
        new_swap = PerspectSwap(
            user_id=user.id,
            card_id=req.card_id,
            category=req.category,
            liked=req.liked
        )
        db.add(new_swap)
        
    db.commit()
    return {"success": True}


@router.delete("/swipe/{card_id}")
def undo_swipe(
    card_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Undo a swipe by deleting the interaction record."""
    existing = db.query(PerspectSwap).filter(
        PerspectSwap.user_id == user.id,
        PerspectSwap.card_id == card_id
    ).first()
    
    if existing:
        db.delete(existing)
        db.commit()
        
    return {"success": True}
