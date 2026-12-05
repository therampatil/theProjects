"""Read-only model for the perspect table in the shared news database."""

from sqlalchemy import Column, BigInteger, Text, DateTime
from sqlalchemy.sql import func
from app.core.database import NewsBase


class PerspectCard(NewsBase):
    __tablename__ = "perspect"

    id = Column(BigInteger, primary_key=True, index=True)
    category = Column(Text, nullable=True)
    title = Column(Text, nullable=False)
    short_description = Column(Text, nullable=True)
    source = Column(Text, nullable=True)
    source_link = Column(Text, nullable=True)
    image_url = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now())
