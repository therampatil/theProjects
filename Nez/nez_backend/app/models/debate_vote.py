from sqlalchemy import Column, Integer, String, PrimaryKeyConstraint, DateTime
from sqlalchemy.sql import func
from app.core.database import Base

class DebateVote(Base):
    __tablename__ = "debate_votes"
    
    user_id = Column(Integer, nullable=False)
    divide_id = Column(Integer, nullable=False)  # Refers to NewsDB TheDivide.id
    stance = Column(String, nullable=False)      # 'for' or 'against'
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
    
    __table_args__ = (
        PrimaryKeyConstraint('user_id', 'divide_id', name='pk_debate_vote'),
    )
