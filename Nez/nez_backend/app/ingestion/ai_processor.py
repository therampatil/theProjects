import re
import logging
from typing import Dict, Any, List
from app.ingestion.base_fetcher import RawIngestionItem

logger = logging.getLogger(__name__)


class ContentAIProcessor:
    """
    AI Processing unit for ingested content.
    Generates summary, title, tags, categories, difficulty, sentiment, reading time, and keywords.
    Uses NLP heuristics with optional LLM enrichment.
    """

    @staticmethod
    def process(item: RawIngestionItem) -> Dict[str, Any]:
        text_for_analysis = f"{item.title} {item.summary or ''} {item.raw_content or ''}"
        
        # 1. Summary generation / cleanup
        summary = item.summary
        if not summary or len(summary.strip()) < 10:
            summary = item.raw_content[:280] + "..." if len(item.raw_content) > 280 else item.raw_content
        
        # Clean HTML tags if any
        summary = re.sub(r'<[^>]+>', '', summary).strip()

        # 2. Reading time calculation (avg 200 words per min)
        words = text_for_analysis.split()
        word_count = len(words)
        reading_time = max(1, round(word_count / 200))
        reading_time_str = f"{reading_time} min read"

        # 3. Keyword extraction (top significant words > 3 chars)
        clean_words = [re.sub(r'[^\w]', '', w).lower() for w in words]
        stopwords = {"this", "that", "with", "from", "have", "more", "about", "their", "there", "which", "would", "could", "also"}
        keywords = list(dict.fromkeys([w for w in clean_words if len(w) > 3 and w not in stopwords]))[:8]

        # 4. Sentiment detection heuristic
        pos_words = {"positive", "gain", "surged", "record", "growth", "win", "success", "launch", "breakthrough", "up"}
        neg_words = {"decline", "loss", "dropped", "crisis", "warning", "fail", "breach", "down", "attack", "death"}

        pos_count = sum(1 for w in clean_words if w in pos_words)
        neg_count = sum(1 for w in clean_words if w in neg_words)

        if pos_count > neg_count:
            sentiment = "Positive"
        elif neg_count > pos_count:
            sentiment = "Negative"
        else:
            sentiment = "Neutral"

        # 5. Difficulty level heuristic (for educational content)
        if any(w in clean_words for w in ["quantum", "algorithm", "macroeconomics", "jurisprudence", "constitutional"]):
            difficulty = "Advanced"
        elif any(w in clean_words for w in ["analysis", "policy", "exam", "strategy", "concept"]):
            difficulty = "Intermediate"
        else:
            difficulty = "Beginner"

        # Combine AI Metadata
        ai_metadata = {
            "summary": summary,
            "reading_time": reading_time_str,
            "keywords": keywords,
            "sentiment": sentiment,
            "difficulty_level": difficulty,
        }

        return ai_metadata
