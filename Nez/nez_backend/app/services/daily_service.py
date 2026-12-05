import random
from datetime import datetime, timezone
from typing import List, Dict
from sqlalchemy.orm import Session

from app.models.user import User
from app.models.user_preference import UserPreference
from app.schemas.daily_schema import (
    TopicCategoryResponse,
    DailyEditionResponse,
)

# All 31+ topic categories specified in the product vision
ALL_TOPIC_CATEGORIES: List[Dict[str, str]] = [
    # Nation & Politics
    {"id": "India", "name": "India & Policy", "emoji": "🇮🇳", "group": "Nation & Politics"},
    {"id": "World", "name": "World Affairs", "emoji": "🌍", "group": "Nation & Politics"},
    {"id": "Law & Constitution", "name": "Law & Courts", "emoji": "⚖️", "group": "Nation & Politics"},
    {"id": "Defence", "name": "Defence & Military", "emoji": "🛡️", "group": "Nation & Politics"},
    {"id": "Local", "name": "Local News", "emoji": "📍", "group": "Nation & Politics"},

    # Business & Economy
    {"id": "Business", "name": "Business & Corporate", "emoji": "💼", "group": "Business & Economy"},
    {"id": "Markets", "name": "Markets & Stocks", "emoji": "📈", "group": "Business & Economy"},
    {"id": "Economy", "name": "Economy & Inflation", "emoji": "💰", "group": "Business & Economy"},
    {"id": "Finance", "name": "Personal Finance", "emoji": "💳", "group": "Business & Economy"},
    {"id": "Real Estate", "name": "Real Estate & Infrastructure", "emoji": "🏡", "group": "Business & Economy"},

    # Tech & Innovation
    {"id": "Artificial Intelligence", "name": "Artificial Intelligence", "emoji": "🤖", "group": "Tech & Future"},
    {"id": "Technology", "name": "Technology & Gadgets", "emoji": "💻", "group": "Tech & Future"},
    {"id": "Startups", "name": "Startups & Funding", "emoji": "🚀", "group": "Tech & Future"},
    {"id": "Space", "name": "Space & Astronomy", "emoji": "🛰️", "group": "Tech & Future"},
    {"id": "Science", "name": "Science & Discoveries", "emoji": "🔬", "group": "Tech & Future"},
    {"id": "Gaming", "name": "Gaming & Esports", "emoji": "🎮", "group": "Tech & Future"},

    # Society & Environment
    {"id": "Environment", "name": "Environment & Climate", "emoji": "🌱", "group": "Society & Life"},
    {"id": "Health", "name": "Health & Fitness", "emoji": "🏥", "group": "Society & Life"},
    {"id": "Education", "name": "Education & Exams", "emoji": "📚", "group": "Society & Life"},
    {"id": "Career", "name": "Career & Skills", "emoji": "🎯", "group": "Society & Life"},
    {"id": "Psychology", "name": "Psychology & Behavior", "emoji": "🧠", "group": "Society & Life"},

    # Lifestyle & Culture
    {"id": "Sports", "name": "Sports & Cricket", "emoji": "🏏", "group": "Culture & Lifestyle"},
    {"id": "Entertainment", "name": "Entertainment & Cinema", "emoji": "🎬", "group": "Culture & Lifestyle"},
    {"id": "Automobile", "name": "Automobile & EVs", "emoji": "🚗", "group": "Culture & Lifestyle"},
    {"id": "Travel", "name": "Travel & Tourism", "emoji": "✈️", "group": "Culture & Lifestyle"},
    {"id": "Food", "name": "Food & Cooking", "emoji": "🍲", "group": "Culture & Lifestyle"},
    {"id": "History", "name": "History & Heritage", "emoji": "📖", "group": "Culture & Lifestyle"},
    {"id": "Culture", "name": "Culture & Arts", "emoji": "🎨", "group": "Culture & Lifestyle"},
    {"id": "Weather", "name": "Weather & Climate Alerts", "emoji": "🌤️", "group": "Culture & Lifestyle"},
    {"id": "Events", "name": "Events & Meetups", "emoji": "📅", "group": "Culture & Lifestyle"},
    {"id": "Social Media Trends", "name": "Social Media Trends", "emoji": "📱", "group": "Culture & Lifestyle"},
]


def get_all_topics() -> List[TopicCategoryResponse]:
    return [TopicCategoryResponse(**t) for t in ALL_TOPIC_CATEGORIES]


def build_daily_edition(user: User, db: Session) -> DailyEditionResponse:
    """
    Generates a personalized Daily Edition for the given user.
    Pulls topics from UserPreference or user preferences, and constructs a structured newspaper layout header.
    """
    # 1. Fetch user's active categories
    prefs = db.query(UserPreference).filter(UserPreference.user_id == user.id).all()
    user_topics = [p.source for p in prefs if p.weight > 0]

    if not user_topics:
        # Default topic selection if user hasn't explicitly chosen topics yet
        user_topics = ["Technology", "India", "Business", "Artificial Intelligence", "Markets"]

    # 3. Format Date & Issue Number
    now = datetime.now(timezone.utc)
    date_str = now.strftime("%A, %B %d, %Y")
    start_of_year = datetime(now.year, 1, 1, tzinfo=timezone.utc)
    issue_number = (now - start_of_year).days + 1

    # 4. Synthesize AI Editor's Note
    username = user.username or "Reader"
    topic_summary = ", ".join(user_topics[:3])
    editor_note = (
        f"Good morning, {username}. Your personal AI editor has curated today's edition focusing on {topic_summary}. "
        f"We've highlighted key widgets designed to give you a calm, focused overview of what matters today."
    )

    return DailyEditionResponse(
        issue_number=issue_number,
        date_str=date_str,
        weather_summary="New Delhi • 28°C • AQI 115",
        editor_note=editor_note,
        user_topics=user_topics,
    )