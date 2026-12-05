"""Read-only model for the shared news database.

Maps to the ``normalized_articles`` table in the separate news Supabase instance.
This backend never writes to this table — it only reads pre-analysed articles.
"""

from sqlalchemy import Column, BigInteger, Text, DateTime, Boolean
from sqlalchemy.sql import func
from app.core.database import NewsBase


class NewsArticle(NewsBase):
    __tablename__ = "articles"

    id = Column(BigInteger, primary_key=True, index=True)
    title = Column(Text, nullable=False)
    url = Column(Text, nullable=False)
    source = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    overview = Column(Text, nullable=True)
    analysis = Column(Text, nullable=True)
    context = Column(Text, nullable=True)
    impact = Column(Text, nullable=True)
    topic_of_news = Column(Text, nullable=True)
    is_breaking = Column(Boolean, default=False)
    category = Column(Text, nullable=True, index=True)
    published_at = Column(DateTime(timezone=True), nullable=True, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    updated_at = Column(DateTime(timezone=True), server_default=func.now())
