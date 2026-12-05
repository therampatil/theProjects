"""Headlines endpoints — read-only from the shared news database."""

from fastapi import APIRouter, Depends, HTTPException, Query, Response
from sqlalchemy import func
from sqlalchemy.orm import Session
from typing import List, Optional

from app.api.deps import get_news_db
from app.models.headline import NewsHeadline
from app.models.maharashtra_headline import MaharashtraHeadline
from app.schemas.headline_schema import NewsHeadlineResponse

router = APIRouter()


@router.get("/maharashtra/latest", response_model=List[NewsHeadlineResponse], response_model_exclude_none=False)
def get_latest_maharashtra_headlines(
    response: Response,
    limit: int = Query(12, ge=1, le=50),
    db: Session = Depends(get_news_db),
):
    """Get the most recent Maharashtra Marathi headlines (strictly freshest published first)."""
    response.headers["Cache-Control"] = "public, max-age=120"
    return (
        db.query(MaharashtraHeadline)
        .order_by(func.coalesce(MaharashtraHeadline.published_at, MaharashtraHeadline.created_at).desc())
        .limit(limit)
        .all()
    )


@router.get("/maharashtra/{headline_id}", response_model=NewsHeadlineResponse, response_model_exclude_none=False)
def read_maharashtra_headline(headline_id: int, db: Session = Depends(get_news_db)):
    """Return a single Maharashtra headline by ID."""
    headline = db.query(MaharashtraHeadline).filter(MaharashtraHeadline.id == headline_id).first()
    if not headline:
        raise HTTPException(status_code=404, detail="Maharashtra headline not found")
    return headline


@router.get("/maharashtra", response_model=List[NewsHeadlineResponse], response_model_exclude_none=False)
def list_maharashtra_headlines(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_news_db),
):
    """Return paginated Marathi headlines from the dedicated maharashtra_headlines table."""
    return (
        db.query(MaharashtraHeadline)
        .order_by(func.coalesce(MaharashtraHeadline.published_at, MaharashtraHeadline.created_at).desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


@router.get("/", response_model=List[NewsHeadlineResponse], response_model_exclude_none=False)
def list_headlines(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    category: Optional[str] = Query(None, description="Filter by category"),
    db: Session = Depends(get_news_db),
):
    """Return paginated headlines from the news database."""
    if category and category.strip().lower() == "maharashtra":
        return (
            db.query(MaharashtraHeadline)
            .order_by(func.coalesce(MaharashtraHeadline.published_at, MaharashtraHeadline.created_at).desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    query = db.query(NewsHeadline)
    if category:
        query = query.filter(NewsHeadline.category.ilike(f"%{category}%"))
    
    return (
        query
        .order_by(func.coalesce(NewsHeadline.published_at, NewsHeadline.created_at).desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


@router.get("/latest", response_model=List[NewsHeadlineResponse], response_model_exclude_none=False)
def get_latest_headlines(
    response: Response,
    limit: int = Query(10, ge=1, le=50),
    category: Optional[str] = Query(None, description="Filter by category (e.g. maharashtra)"),
    db: Session = Depends(get_news_db),
):
    """Get the most recent headlines (strictly freshest published first)."""
    response.headers["Cache-Control"] = "public, max-age=120"

    if category and category.strip().lower() == "maharashtra":
        return (
            db.query(MaharashtraHeadline)
            .order_by(func.coalesce(MaharashtraHeadline.published_at, MaharashtraHeadline.created_at).desc())
            .limit(limit)
            .all()
        )

    return (
        db.query(NewsHeadline)
        .order_by(func.coalesce(NewsHeadline.published_at, NewsHeadline.created_at).desc())
        .limit(limit)
        .all()
    )


@router.get("/{headline_id}", response_model=NewsHeadlineResponse, response_model_exclude_none=False)
def read_headline(headline_id: int, db: Session = Depends(get_news_db)):
    """Return a single headline by ID (checks headlines then maharashtra_headlines)."""
    headline = db.query(NewsHeadline).filter(NewsHeadline.id == headline_id).first()
    if not headline:
        headline = db.query(MaharashtraHeadline).filter(MaharashtraHeadline.id == headline_id).first()
    if not headline:
        raise HTTPException(status_code=404, detail="Headline not found")
    return headline
