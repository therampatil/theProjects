"""On-demand AI analysis endpoint.

POST /articles/{article_id}/analyze
    - Auth required.
    - If analysis, context, and impact are already present in the DB → returns
      the article data immediately (cache-hit, fast path).
    - Otherwise → calls NVIDIA AI, writes results back to the news DB, and
      returns the enriched article.

Response schema:
    {
        "id": int,
        "title": str,
        "overview": str | null,
        "analysis": str | null,
        "context": str | null,
        "impact": str | null,
        "generated": bool   # true = freshly generated, false = served from DB cache
    }
"""

import logging

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session
from typing import Optional, Any

from app.api.deps import get_current_user, get_news_db
from app.core.config import settings
from app.models.news_article import NewsArticle
from app.models.maharashtra_article import MaharashtraArticle
from app.models.maharashtra_headline import MaharashtraHeadline
from app.models.user import User
from app.services.ai_processing_service import generate_article_analysis

logger = logging.getLogger(__name__)
router = APIRouter()


class AnalysisResponse(BaseModel):
    id: int
    title: str
    overview: Optional[str] = None
    analysis: Optional[str] = None
    context: Optional[str] = None
    impact: Optional[str] = None
    generated: bool  # True = AI just generated it; False = served from cache


def _is_analysis_complete(article: Any) -> bool:
    """Return True if all three AI fields are populated and non-empty."""
    return bool(
        (article.analysis and article.analysis.strip())
        and (article.context and article.context.strip())
        and (article.impact and article.impact.strip())
    )


@router.post("/{article_id}/analyze", response_model=AnalysisResponse)
def analyze_article(
    article_id: int,
    url: Optional[str] = None,
    title: Optional[str] = None,
    headline_id: Optional[int] = None,
    language: Optional[str] = None,
    category: Optional[str] = None,
    news_db: Session = Depends(get_news_db),
    current_user: User = Depends(get_current_user),
):
    """Check DB for existing analysis; generate via AI if missing.
    
    Supports both news articles and headlines (including Maharashtra Marathi headlines).
    """
    # ── 1. Fetch article ──────────────────────────────────────────────────────
    is_marathi = (
        (language and language.strip().lower() == "mr")
        or (category and category.strip().lower() == "maharashtra")
    )
    is_maharashtra = False
    article = None

    clean_url = url.strip() if url and url.strip() else None
    clean_title = title.strip() if title and title.strip() else None

    # Step 1: Match by URL if provided (100% disambiguation across headlines and articles)
    if clean_url:
        if is_marathi:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.url == clean_url).first()
            if article:
                is_maharashtra = True
        if not article:
            article = news_db.query(NewsArticle).filter(NewsArticle.url == clean_url).first()
        if not article and not is_maharashtra:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.url == clean_url).first()
            if article:
                is_maharashtra = True

    # Step 2: Check if this was a Maharashtra headline (by headline_id, article_id, or url)
    if not article and (is_marathi or headline_id):
        target_hl_id = headline_id or article_id
        mh_headline = news_db.query(MaharashtraHeadline).filter(
            (MaharashtraHeadline.id == target_hl_id) |
            ((MaharashtraHeadline.article_url == clean_url) if clean_url else False)
        ).first()
        if mh_headline:
            is_maharashtra = True
            # Find MaharashtraArticle matching the headline's URL
            if mh_headline.article_url:
                article = news_db.query(MaharashtraArticle).filter(
                    MaharashtraArticle.url == mh_headline.article_url
                ).first()
            if not article and mh_headline.headline:
                article = news_db.query(MaharashtraArticle).filter(
                    MaharashtraArticle.title == mh_headline.headline
                ).first()
            # If still not in MaharashtraArticle, synthesize/insert a row from the headline
            if not article:
                article = MaharashtraArticle(
                    title=mh_headline.headline,
                    url=mh_headline.article_url,
                    source=mh_headline.source,
                    image_url=mh_headline.image_url,
                    overview=mh_headline.overview,
                    topic_of_news=mh_headline.topic_of_news,
                    category="Maharashtra",
                    language="mr",
                    published_at=mh_headline.published_at,
                )
                news_db.add(article)
                try:
                    news_db.flush()
                except Exception:
                    news_db.rollback()
                    article = news_db.query(MaharashtraArticle).filter(
                        MaharashtraArticle.url == mh_headline.article_url
                    ).first()

    # Step 3: Match by title if provided
    if not article and clean_title:
        if is_marathi:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.title == clean_title).first()
            if article:
                is_maharashtra = True
        if not article:
            article = news_db.query(NewsArticle).filter(NewsArticle.title == clean_title).first()
        if not article and not is_maharashtra:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.title == clean_title).first()
            if article:
                is_maharashtra = True

    # Step 4: Fallback to ID lookup
    if not article:
        if is_marathi:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()
            if article:
                is_maharashtra = True
        if not article:
            article = news_db.query(NewsArticle).filter(NewsArticle.id == article_id).first()
        if not article and not is_maharashtra:
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()
            if article:
                is_maharashtra = True

    # Step 5: Fallback to English NewsHeadline table
    if not article:
        from app.models.headline import NewsHeadline
        headline = news_db.query(NewsHeadline).filter(NewsHeadline.id == article_id).first()
        if headline and headline.article_url:
            article = news_db.query(NewsArticle).filter(NewsArticle.url == headline.article_url).first()
            if not article and is_marathi:
                article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.url == headline.article_url).first()
                if article:
                    is_maharashtra = True
            if not article:
                article = news_db.query(NewsArticle).filter(NewsArticle.title == headline.headline).first()

    if not article:
        raise HTTPException(status_code=404, detail="Article not found")

    # ── 2. Cache hit — all fields present ────────────────────────────────────
    if _is_analysis_complete(article):
        logger.info("[analysis] Cache hit for article_id=%s", article_id)
        return AnalysisResponse(
            id=article.id,
            title=article.title,
            overview=article.overview,
            analysis=article.analysis,
            context=article.context,
            impact=article.impact,
            generated=False,
        )

    # ── 3. Cache miss — need AI generation ───────────────────────────────────
    if not settings.NVIDIA_API_KEY:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="AI analysis is not configured. Please set NVIDIA_API_KEY.",
        )

    # Determine language (default to 'mr' if article is Marathi / Maharashtra)
    target_lang = "en"
    if language:
        target_lang = language.strip().lower()
    elif (
        is_maharashtra
        or (getattr(article, "language", "") or "").lower() == "mr"
        or (getattr(article, "category", "") or "").lower() == "maharashtra"
    ):
        target_lang = "mr"

    logger.info("[analysis] Generating analysis for article_id=%s title=%r (lang=%s)", article_id, article.title, target_lang)

    try:
        result = generate_article_analysis(
            title=article.title,
            overview=article.overview,
            source=article.source,
            nvidia_api_key=settings.NVIDIA_API_KEY,
            groq_api_key=settings.GROQ_API_KEY,
            language=target_lang,
        )
    except RuntimeError as exc:
        logger.error("[analysis] AI generation failed for article_id=%s: %s", article_id, exc)
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="AI analysis service is temporarily unavailable. Please try again.",
        )

    # ── 4. Write back to news DB ──────────────────────────────────────────────
    try:
        article.analysis = result["analysis"] or article.analysis
        article.context  = result["context"]  or article.context
        article.impact   = result["impact"]   or article.impact
        news_db.commit()
        news_db.refresh(article)
        logger.info("[analysis] Saved AI results for article_id=%s", article_id)
    except Exception as exc:
        news_db.rollback()
        logger.error("[analysis] DB write failed for article_id=%s: %s", article_id, exc)
        # Still return the generated content even if DB write failed
        return AnalysisResponse(
            id=article.id,
            title=article.title,
            overview=article.overview,
            analysis=result["analysis"],
            context=result["context"],
            impact=result["impact"],
            generated=True,
        )

    return AnalysisResponse(
        id=article.id,
        title=article.title,
        overview=article.overview,
        analysis=article.analysis,
        context=article.context,
        impact=article.impact,
        generated=True,
    )
