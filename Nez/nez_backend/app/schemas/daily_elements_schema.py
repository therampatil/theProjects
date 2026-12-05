from pydantic import BaseModel, Field, model_validator
from typing import List, Optional, Any
from datetime import datetime, date



class TheDivideResponse(BaseModel):
    id: int
    topic_date: date
    title: str
    description: Optional[str] = None
    tags: Optional[List[str]] = []
    argument_for: Optional[str] = None
    argument_against: Optional[str] = None
    vote_for_count: int
    vote_against_count: int
    user_stance: Optional[str] = None
    source_article_url: Optional[str] = None
    category: Optional[str] = None
    image_url: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class DebateVoteRequest(BaseModel):
    stance: str = Field(..., description="'for' or 'against'")
