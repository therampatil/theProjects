import datetime
from sqlalchemy import Column, Integer, String, Text, JSON, DateTime
from app.core.database import Base


class CentralizedContent(Base):
    __tablename__ = "centralized_content"

    id = Column(Integer, primary_key=True, index=True)
    content_hash = Column(String(64), unique=True, index=True, nullable=False)
    source_name = Column(String(100), index=True, nullable=False)
    title = Column(String(500), nullable=False)
    summary = Column(Text, nullable=True)
    raw_content = Column(Text, nullable=True)
    original_url = Column(String(1000), nullable=True)
    
    widget_types = Column(JSON, nullable=False, default=list)
    categories = Column(JSON, nullable=False, default=list)
    tags = Column(JSON, nullable=False, default=list)
    
    ai_metadata = Column(JSON, nullable=False, default=dict)
    structured_data = Column(JSON, nullable=False, default=dict)
    
    language = Column(String(10), default="en")
    published_at = Column(DateTime(timezone=True), nullable=True, index=True)
    fetched_at = Column(DateTime(timezone=True), default=datetime.datetime.utcnow, index=True)
    expires_at = Column(DateTime(timezone=True), nullable=True)
