from typing import List, Optional
from pydantic import BaseModel


class TopicCategoryResponse(BaseModel):
    id: str
    name: str
    emoji: str
    group: str  # e.g., "Nation & World", "Tech & Future", "Lifestyle & Society"


class DailyEditionResponse(BaseModel):
    issue_number: int
    date_str: str
    weather_summary: str
    editor_note: str
    user_topics: List[str] = []


class UpdateDailyTopicsPayload(BaseModel):
    topics: List[str]
