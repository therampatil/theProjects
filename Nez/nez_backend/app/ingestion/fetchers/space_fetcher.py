import requests
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class SpaceFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "NASA"

    @property
    def default_widget_types(self) -> List[str]:
        return ["spaceTech", "learnToday", "didYouKnow"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        # NASA APOD (Astronomy Picture of the Day) API
        try:
            url = "https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY"
            res = requests.get(url, timeout=5).json()

            if "title" in res and "explanation" in res:
                structured = {
                    "agency": "NASA",
                    "mission": res.get("title"),
                    "date": res.get("date", "Today"),
                    "description": res.get("explanation")[:300] + "...",
                }

                item = RawIngestionItem(
                    source_name=self.source_name,
                    title=f"NASA: {res.get('title')}",
                    raw_content=res.get("explanation"),
                    summary=res.get("explanation")[:280] + "...",
                    original_url=res.get("hdurl") or res.get("url"),
                    categories=["technology", "space", "science"],
                    tags=["NASA", "Space", "Astronomy", "APOD"],
                    widget_types=["spaceTech", "learnToday", "didYouKnow"],
                    structured_data=structured,
                )
                items.append(item)
        except Exception as e:
            logger.error(f"Error fetching NASA APOD: {e}")

        # Fallback ISRO Gaganyaan / Artemis item if API fails or for variety
        items.append(RawIngestionItem(
            source_name="ISRO",
            title="ISRO Gaganyaan Human Spaceflight Mission",
            raw_content="India's first human spaceflight mission Gaganyaan aiming to send astronauts to Low Earth Orbit.",
            summary="India's first human spaceflight mission Gaganyaan aiming to send astronauts to Low Earth Orbit.",
            categories=["technology", "space"],
            tags=["ISRO", "Gaganyaan", "SpaceTech", "India"],
            widget_types=["spaceTech"],
            structured_data={
                "agency": "ISRO",
                "mission": "Gaganyaan Mission (Test Flight)",
                "date": "Upcoming",
                "description": "India's first human spaceflight mission aiming to send astronauts to Low Earth Orbit."
            },
        ))

        return items
