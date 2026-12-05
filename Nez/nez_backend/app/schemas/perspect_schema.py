from pydantic import BaseModel, ConfigDict
from datetime import datetime
from typing import Optional


class PerspectCardResponse(BaseModel):
    """Response schema for a single Perspect card."""
    model_config = ConfigDict(from_attributes=True)
    
    id: int
    category: Optional[str] = None
    title: str
    short_description: Optional[str] = None
    source: Optional[str] = None
    source_link: Optional[str] = None
    image_url: Optional[str] = None
    created_at: datetime
    updated_at: datetime


class PerspectSwipeRequest(BaseModel):
    """Schema for recording a user swipe on a Perspect card."""
    card_id: int
    category: str
    liked: bool
