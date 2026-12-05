import logging
from typing import List
from sqlalchemy.orm import Session

from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem
from app.models.centralized_content import CentralizedContent

logger = logging.getLogger(__name__)


class QuizGeneratorFetcher(BaseFetcher):
    def __init__(self, db: Session = None):
        self.db = db

    @property
    def source_name(self) -> str:
        return "Internal AI Generator"

    @property
    def default_widget_types(self) -> List[str]:
        return ["upscQuiz", "dailyQuiz", "upsc"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        question = "Which Indian state recently launched the 'Green Energy Corridor II' project for renewable energy integration?"
        options = [
            {"label": "A) Gujarat", "is_correct": False},
            {"label": "B) Tamil Nadu", "is_correct": False},
            {"label": "C) Rajasthan", "is_correct": True},
            {"label": "D) Maharashtra", "is_correct": False},
        ]
        explanation = "Rajasthan initiated the Green Energy Corridor Phase II project to evacuate 13 GW of renewable power."

        # If DB session is provided, attempt to generate a dynamic MCQ from stored content!
        if self.db:
            try:
                latest_content = (
                    self.db.query(CentralizedContent)
                    .filter(CentralizedContent.source_name != "Internal AI Generator")
                    .order_by(CentralizedContent.fetched_at.desc())
                    .first()
                )
                if latest_content and latest_content.title:
                    question = f"Regarding recent updates in {latest_content.categories[0] if latest_content.categories else 'general knowledge'}, which statement is correct regarding: '{latest_content.title}'?"
                    explanation = f"Source context from {latest_content.source_name}: {latest_content.summary or latest_content.title}"
                    options = [
                        {"label": f"A) {latest_content.title[:45]}...", "is_correct": True},
                        {"label": "B) Implementation postponed indefinitely", "is_correct": False},
                        {"label": "C) Rejected by international tribunal", "is_correct": False},
                        {"label": "D) Applies exclusively to private corporations", "is_correct": False},
                    ]
            except Exception as e:
                logger.error(f"Error generating dynamic quiz from Nez DB content: {e}")

        structured = {
            "question": question,
            "options": options,
            "explanation": explanation,
        }

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title="Daily UPSC & General Knowledge Quiz",
            raw_content=f"Question: {question}\nExplanation: {explanation}",
            summary=f"Daily quiz: {question}",
            categories=["education", "quiz"],
            tags=["Quiz", "UPSC", "MCQ", "DailyQuiz", "AI"],
            widget_types=["upscQuiz", "dailyQuiz", "upsc"],
            structured_data=structured,
        ))

        return items
