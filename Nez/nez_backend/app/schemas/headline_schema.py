"""Pydantic schemas for news headlines (read from the shared news database)."""

from pydantic import BaseModel, ConfigDict
from datetime import datetime
from typing import Optional


class NewsHeadlineResponse(BaseModel):
    """Response schema for a single news headline."""
    model_config = ConfigDict(from_attributes=True)
    
    id: int
    headline: str
    article_url: str
    source: Optional[str] = None
    image_url: Optional[str] = None
    category: Optional[str] = None
    overview: Optional[str] = None
    topic_of_news: Optional[str] = None
    language: Optional[str] = "en"
    is_breaking: Optional[bool] = False
    published_at: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
