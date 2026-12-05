from pydantic import BaseModel
from typing import Optional

class GameCardResponse(BaseModel):
    id: int
    headline: str
    is_real: bool
    category: str
    source: str
    explanation: str

    class Config:
        from_attributes = True
