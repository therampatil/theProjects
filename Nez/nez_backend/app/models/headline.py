"""Read-only model for the shared news database headlines table.

Maps to the ``event_headlines`` table in the separate news Supabase instance.
This backend never writes to this table — it only reads pre-analysed headlines.
"""

from sqlalchemy import Column, BigInteger, Text, DateTime, Boolean
from sqlalchemy.sql import func
from app.core.database import NewsBase


class NewsHeadline(NewsBase):
    __tablename__ = "headlines"

    id = Column(BigInteger, primary_key=True, index=True)
    headline = Column("title", Text, nullable=False)
    article_url = Column("url", Text, nullable=False)
    source = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    category = Column(Text, nullable=True, index=True)
    overview = Column(Text, nullable=True)
    topic_of_news = Column(Text, nullable=True)
    is_breaking = Column(Boolean, default=False)
    published_at = Column(DateTime(timezone=True), nullable=True, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    updated_at = Column(DateTime(timezone=True), server_default=func.now())
