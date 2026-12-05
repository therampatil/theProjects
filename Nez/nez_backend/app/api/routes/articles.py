"""Article endpoints — read-only from the shared news database."""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import case, or_, func
from sqlalchemy.orm import Session
from typing import List, Optional

from app.api.deps import get_current_user, get_news_db
from app.models.news_article import NewsArticle
from app.models.maharashtra_article import MaharashtraArticle
from app.models.user import User
from app.schemas.article_schema import NewsArticleResponse

router = APIRouter()


@router.get("/search", response_model=List[NewsArticleResponse], response_model_exclude_none=False)
def search_articles(
    q: str,
    skip: int = 0,
    limit: int = 30,
    db: Session = Depends(get_news_db),
    current_user: User = Depends(get_current_user),  # noqa: ARG001
):
    """Search articles by title, source, topic, and analysis fields."""
    query = q.strip()
    if not query:
        return []

    limit = max(1, min(limit, 100))
    pattern = f"%{query}%"

    title_match = NewsArticle.title.ilike(pattern)
    source_match = NewsArticle.source.ilike(pattern)
    category_match = NewsArticle.category.ilike(pattern)
    overview_match = NewsArticle.overview.ilike(pattern)
    analysis_match = NewsArticle.analysis.ilike(pattern)
    context_match = NewsArticle.context.ilike(pattern)
    impact_match = NewsArticle.impact.ilike(pattern)

    relevance_score = (
        case((title_match, 4), else_=0)
        + case((source_match, 3), else_=0)
        + case((category_match, 3), else_=0)
        + case((overview_match, 2), else_=0)
        + case((analysis_match, 1), else_=0)
        + case((context_match, 1), else_=0)
        + case((impact_match, 1), else_=0)
    )

    return (
        db.query(NewsArticle)
        .filter(
            or_(
                title_match,
                source_match,
                category_match,
                overview_match,
                analysis_match,
                context_match,
                impact_match,
            )
        )
        .order_by(relevance_score.desc(), NewsArticle.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


@router.get("/trending-topics", response_model=List[str])
def get_trending_topics(db: Session = Depends(get_news_db)):
    """Return top trending categories/topics."""
    results = (
        db.query(NewsArticle.category)
        .filter(NewsArticle.category.isnot(None))
        .group_by(NewsArticle.category)
        .order_by(func.count(NewsArticle.id).desc())
        .limit(12)
        .all()
    )
    return [r[0] for r in results if r[0]]


@router.get("/", response_model=List[NewsArticleResponse], response_model_exclude_none=False)
def list_articles(
    skip: int = 0,
    limit: int = 20,
    category: Optional[str] = None,
    db: Session = Depends(get_news_db),
):
    """Return paginated articles from the news database (supports category filtering)."""
    if category and category.strip().lower() == "maharashtra":
        return (
            db.query(MaharashtraArticle)
            .order_by(MaharashtraArticle.created_at.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    query = db.query(NewsArticle)
    if category:
        query = query.filter(NewsArticle.category.ilike(category.strip()))

    return (
        query
        .order_by(NewsArticle.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


@router.get("/maharashtra", response_model=List[NewsArticleResponse], response_model_exclude_none=False)
def list_maharashtra_articles(
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_news_db),
):
    """Return paginated Marathi articles from the dedicated maharashtra_articles table."""
    return (
        db.query(MaharashtraArticle)
        .order_by(MaharashtraArticle.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )


@router.get("/maharashtra/{article_id}", response_model=NewsArticleResponse, response_model_exclude_none=False)
def read_maharashtra_article(article_id: int, db: Session = Depends(get_news_db)):
    """Return a single Maharashtra article by ID."""
    article = db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()
    if not article:
        raise HTTPException(status_code=404, detail="Article not found")
    return article


@router.get("/{article_id}", response_model=NewsArticleResponse, response_model_exclude_none=False)
def read_article(
    article_id: int,
    category: Optional[str] = None,
    language: Optional[str] = None,
    db: Session = Depends(get_news_db),
):
    """Return a single article by ID (checks standard articles then maharashtra_articles)."""
    article = None
    if (language and language.strip().lower() == "mr") or (category and category.strip().lower() == "maharashtra"):
        article = db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()

    if not article:
        article = db.query(NewsArticle).filter(NewsArticle.id == article_id).first()
    if not article:
        article = db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()
    if not article:
        raise HTTPException(status_code=404, detail="Article not found")
    return article
