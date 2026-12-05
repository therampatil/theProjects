"""Pydantic schemas for news articles (read from the shared news database)."""

from pydantic import BaseModel, ConfigDict
from datetime import datetime
from typing import Optional


class NewsArticleResponse(BaseModel):
    """Response schema for a single news article."""
    model_config = ConfigDict(from_attributes=True)
    
    id: int
    title: str
    url: str
    source: Optional[str] = None
    image_url: Optional[str] = None
    overview: Optional[str] = None
    analysis: Optional[str] = None
    context: Optional[str] = None
    impact: Optional[str] = None
    topic_of_news: Optional[str] = None
    is_breaking: Optional[bool] = False
    category: Optional[str] = None
    language: Optional[str] = None
    published_at: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
