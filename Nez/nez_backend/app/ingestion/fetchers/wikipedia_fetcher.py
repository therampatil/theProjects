import requests
import datetime
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class WikipediaFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Wikipedia"

    @property
    def default_widget_types(self) -> List[str]:
        return ["didYouKnow", "learnToday"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        trivia_text = "Honey never spoils. Archaeologists have found pots of honey in ancient Egyptian tombs that are over 3,000 years old and still perfectly edible!"
        title_text = "Did you know?"
        wiki_url = "https://en.wikipedia.org/wiki/Main_Page"

        try:
            today = datetime.datetime.now()
            url = f"https://en.wikipedia.org/api/rest_v1/feed/onthisday/events/{today.month}/{today.day}"
            res = requests.get(url, headers={"User-Agent": "NezApp/1.0"}, timeout=5).json()

            if 'events' in res and len(res['events']) > 0:
                event = res['events'][0]
                year = event.get('year', '')
                fact = event.get('text', '')
                title_text = f"On this day in {year}"
                trivia_text = fact
                
                pages = event.get('pages', [])
                if pages:
                    wiki_url = pages[0].get('content_urls', {}).get('desktop', {}).get('page', wiki_url)
        except Exception as e:
            logger.error(f"Wikipedia API error: {e}")

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title=f"Trivia: {title_text}",
            raw_content=trivia_text,
            summary=trivia_text,
            categories=["knowledge", "trivia"],
            tags=["Trivia", "DidYouKnow", "Wikipedia", "Knowledge"],
            widget_types=["didYouKnow", "learnToday"],
            structured_data={
                "title": title_text,
                "fact": trivia_text,
                "trivia": trivia_text,
                "source": "Wikipedia",
                "url": wiki_url,
            },
        ))

        return items
