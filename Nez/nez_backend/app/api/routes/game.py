"""Daily 'Real or Fake?' Game endpoints."""

import datetime
import random
from typing import List, Optional
from fastapi import APIRouter, Depends, Query, Response
from sqlalchemy.orm import Session

from app.api.deps import get_news_db
from app.models.headline import NewsHeadline
from app.schemas.game_schema import GameCardResponse

router = APIRouter()

# Curated pool of plausible fake headlines + fact-checked explanations
CURATED_FAKE_CARDS = [
    {
        "id": 1001,
        "headline": "OpenAI launches GPT-5, capable of passing the bar exam with 90% accuracy",
        "is_real": False,
        "category": "Technology",
        "source": "Nez AI / Mythbusters",
        "explanation": "This is FAKE! While GPT-4 passed the bar exam, OpenAI has not released GPT-5 with this claim. Viral posts regularly fabricate AI release benchmarks.",
    },
    {
        "id": 1002,
        "headline": "Government of India makes coding mandatory in all schools starting Class 1 from next academic year",
        "is_real": False,
        "category": "Education",
        "source": "WhatsApp Forward / Debunked",
        "explanation": "This is FAKE! While NEP 2020 introduces computational thinking in middle school (Class 6 onwards), no mandatory Class 1 coding rule exists.",
    },
    {
        "id": 1003,
        "headline": "Reliance Jio announces unlimited free 5G data exclusively for college students with valid IDs",
        "is_real": False,
        "category": "Technology",
        "source": "Viral Rumour",
        "explanation": "This is FAKE! Jio never introduced a student-only free 5G tier. Phishing messages often use fake telecom offers to steal student data.",
    },
    {
        "id": 1004,
        "headline": "Bengaluru AI startup claims algorithm completely replaces CA qualification exam in 3 weeks",
        "is_real": False,
        "category": "Business",
        "source": "Unverified Social Claim",
        "explanation": "This is FAKE! ICAI qualifications cannot be replaced or bypassed by short courses or external algorithms.",
    },
    {
        "id": 1005,
        "headline": "RBI announces withdrawal of ₹500 notes from circulation by end of next financial quarter",
        "is_real": False,
        "category": "Economy",
        "source": "Fact-Checked by PIB",
        "explanation": "This is FAKE! PIB Fact Check repeatedly warned against viral rumours claiming ₹500 notes will be demonetised or phased out.",
    },
    {
        "id": 1006,
        "headline": "NASA discovers evidence of ancient wooden structures beneath the surface of Mars",
        "is_real": False,
        "category": "Science",
        "source": "Sensationalist Tabloid",
        "explanation": "This is FAKE! NASA rover imaging artifacts are frequently misrepresented by sensationalist blogs as artificial or biological structures.",
    },
    {
        "id": 1007,
        "headline": "Government launches official short-video app 'BharatReel' to replace banned apps",
        "is_real": False,
        "category": "Tech",
        "source": "Internet Rumour",
        "explanation": "This is FAKE! The Indian government did ban short-video apps in 2020, but never launched a state-run replacement called BharatReel.",
    },
    {
        "id": 1008,
        "headline": "IIT Bombay introduces a 1-year executive MBA at a subsidised flat fee of ₹2 lakhs",
        "is_real": False,
        "category": "Education",
        "source": "Social Media Ad Scam",
        "explanation": "This is FAKE! SJMSOM at IIT Bombay does not run a ₹2 lakh 1-year MBA program. Beware of educational franchise scams on social feeds.",
    },
]

CURATED_REAL_CARDS = [
    {
        "id": 2001,
        "headline": "ISRO successfully docks two spacecraft in orbit for the first time in Indian space history",
        "is_real": True,
        "category": "Science",
        "source": "ISRO Press Release",
        "explanation": "This is REAL! ISRO's SpaDeX mission achieved the first-ever space docking by India in January 2025, making India the 4th country with this capability.",
    },
    {
        "id": 2002,
        "headline": "Zepto becomes the fastest Indian startup to reach $1 billion in annualised revenue run rate",
        "is_real": True,
        "category": "Business",
        "source": "Economic Times",
        "explanation": "This is REAL! Zepto hit this quick-commerce milestone in 2024, demonstrating rapid expansion in Indian ultra-fast grocery delivery.",
    },
    {
        "id": 2003,
        "headline": "Supreme Court of India rules digital messages and chat histories admissible as legal evidence",
        "is_real": True,
        "category": "Legal",
        "source": "LiveLaw / Supreme Court",
        "explanation": "This is REAL! The Indian Evidence Act and court precedents recognize properly certified electronic records and chat histories as admissible evidence.",
    },
    {
        "id": 2004,
        "headline": "India overtakes Japan in nominal GDP rankings to become the 4th largest global economy",
        "is_real": True,
        "category": "Economy",
        "source": "IMF Economic Outlook",
        "explanation": "This is REAL! India climbed to the fourth spot in global GDP rankings, with projections to surpass Germany in the coming years.",
    },
    {
        "id": 2005,
        "headline": "Researchers successfully train bees to detect explosive landmines using odor conditioning",
        "is_real": True,
        "category": "Science",
        "source": "Scientific American",
        "explanation": "This is REAL! Honeybees have been trained using classical Pavlovian conditioning to swarm around the scent of TNT and unexploded ordnance.",
    },
    {
        "id": 2006,
        "headline": "Scientists synthesize biodegradable battery made entirely from paper and zinc",
        "is_real": True,
        "category": "Technology",
        "source": "Nature Communications",
        "explanation": "This is REAL! Swiss researchers developed a water-activated disposable paper battery that dissolves safely in compost after single use.",
    },
]

@router.get("/daily", response_model=List[GameCardResponse])
def get_daily_game(
    response: Response,
    db: Session = Depends(get_news_db),
):
    """
    Returns today's 5-card 'Real or Fake?' challenge.
    Rotates daily so all users get a unified daily puzzle,
    enriched with live headlines when available.
    """
    # Cache for 10 minutes on clients
    response.headers["Cache-Control"] = "public, max-age=600"

    today_seed = datetime.date.today().toordinal()
    rng = random.Random(today_seed)

    real_candidates: List[dict] = []

    # Attempt to pull genuine recent headlines from news DB
    try:
        headlines = (
            db.query(NewsHeadline)
            .filter(NewsHeadline.overview.isnot(None))
            .order_by(NewsHeadline.published_at.desc())
            .limit(15)
            .all()
        )
        for h in headlines:
            if h.headline and len(h.headline) > 25 and h.overview and len(h.overview) > 30:
                real_candidates.append({
                    "id": int(h.id),
                    "headline": h.headline.strip(),
                    "is_real": True,
                    "category": (h.category or "News").capitalize(),
                    "source": h.source or "Verified Press",
                    "explanation": f"This is REAL! Verified from {h.source or 'official reports'}: {h.overview.strip()[:180]}...",
                })
    except Exception:
        pass

    # Blend with curated real cards
    combined_real = list(CURATED_REAL_CARDS)
    if real_candidates:
        combined_real = real_candidates[:3] + CURATED_REAL_CARDS

    rng.shuffle(combined_real)
    selected_real = combined_real[:3]

    fakes = list(CURATED_FAKE_CARDS)
    rng.shuffle(fakes)
    selected_fake = fakes[:2]

    deck = selected_real + selected_fake
    rng.shuffle(deck)

    return deck
