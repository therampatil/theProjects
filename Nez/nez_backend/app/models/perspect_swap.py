from sqlalchemy import Column, Integer, BigInteger, String, Boolean, DateTime, ForeignKey, Index
from sqlalchemy.sql import func
from app.core.database import Base


class PerspectSwap(Base):
    """Stores user swipe history for Perspect cards."""
    __tablename__ = "perspect_swaps"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False)
    card_id = Column(BigInteger, index=True, nullable=False)  # references PerspectCard.id in NewsDB
    category = Column(String, nullable=False)
    liked = Column(Boolean, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    __table_args__ = (
        Index("idx_perspect_swap_user_card", "user_id", "card_id", unique=True),
    )
