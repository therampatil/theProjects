"""Read-only model for the dedicated Maharashtra Marathi news headlines table.

Maps to the ``maharashtra_headlines`` table in the news Supabase instance.
"""

from sqlalchemy import Column, BigInteger, Text, DateTime, Boolean
from sqlalchemy.sql import func
from app.core.database import NewsBase


class MaharashtraHeadline(NewsBase):
    __tablename__ = "maharashtra_headlines"

    id = Column(BigInteger, primary_key=True, index=True)
    headline = Column("title", Text, nullable=False)
    article_url = Column("url", Text, nullable=False)
    source = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    category = Column(Text, nullable=True, default="Maharashtra", index=True)
    overview = Column(Text, nullable=True)
    topic_of_news = Column(Text, nullable=True)
    language = Column(Text, nullable=True, default="mr")
    is_breaking = Column(Boolean, default=False)
    published_at = Column(DateTime(timezone=True), nullable=True, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    updated_at = Column(DateTime(timezone=True), server_default=func.now())
