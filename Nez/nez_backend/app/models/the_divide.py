from sqlalchemy import Column, BigInteger, Text, Integer, DateTime, Date
from sqlalchemy.dialects.postgresql import ARRAY
from sqlalchemy.sql import func
from app.core.database import NewsBase

class TheDivide(NewsBase):
    __tablename__ = "the_divide"

    id = Column(BigInteger, primary_key=True, index=True)
    topic_date = Column(Date, nullable=False)
    title = Column(Text, nullable=False)
    description = Column(Text, nullable=True)
    tags = Column(ARRAY(Text), nullable=True)
    argument_for = Column(Text, nullable=True)
    argument_against = Column(Text, nullable=True)
    vote_for_count = Column(Integer, default=0)
    vote_against_count = Column(Integer, default=0)
    source_article_url = Column(Text, nullable=True)
    category = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
