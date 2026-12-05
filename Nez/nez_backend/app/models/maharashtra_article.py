"""Read-only model for the dedicated Maharashtra Marathi news database table.

Maps to the ``maharashtra_articles`` table in the news Supabase instance.
"""

from sqlalchemy import Column, BigInteger, Text, DateTime, Boolean
from sqlalchemy.sql import func
from app.core.database import NewsBase


class MaharashtraArticle(NewsBase):
    __tablename__ = "maharashtra_articles"

    id = Column(BigInteger, primary_key=True, index=True)
    title = Column(Text, nullable=False)
    url = Column(Text, nullable=False, unique=True)
    source = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    overview = Column(Text, nullable=True)
    analysis = Column(Text, nullable=True)
    context = Column(Text, nullable=True)
    impact = Column(Text, nullable=True)
    topic_of_news = Column(Text, nullable=True)
    is_breaking = Column(Boolean, default=False)
    category = Column(Text, nullable=True, default="Maharashtra", index=True)
    language = Column(Text, nullable=False, default="mr", index=True)
    published_at = Column(DateTime(timezone=True), nullable=True, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    updated_at = Column(DateTime(timezone=True), server_default=func.now())
