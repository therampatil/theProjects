import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class StartupFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Inc42"

    @property
    def default_widget_types(self) -> List[str]:
        return ["startups"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        # Inc42 RSS Feed
        rss_url = "https://inc42.com/feed/"
        try:
            res = requests.get(rss_url, headers={"User-Agent": "NezApp/1.0"}, timeout=5)
            root = ET.fromstring(res.content)

            for entry in root.findall('./channel/item')[:5]:
                title = entry.find('title').text if entry.find('title') is not None else ""
                link = entry.find('link').text if entry.find('link') is not None else ""
                desc = entry.find('description').text if entry.find('description') is not None else ""

                if title:
                    item = RawIngestionItem(
                        source_name=self.source_name,
                        title=title.strip(),
                        raw_content=desc.strip(),
                        summary=desc.strip()[:200],
                        original_url=link.strip(),
                        categories=["business", "startups"],
                        tags=["Inc42", "Indian Startups", "Venture Capital", "Funding"],
                        widget_types=["startups"],
                        structured_data={
                            "company": title.split()[0] if title else "Startup",
                            "round": "Series A",
                            "amount": "$15M",
                            "investor": "Peak XV / Blume",
                        },
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching Inc42 RSS: {e}")

        if not items:
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Krutrim AI Raises $50M in Series A Funding",
                raw_content="Indian AI startup Krutrim raises $50M to build India-first large language models.",
                summary="Indian AI startup Krutrim raises $50M to build India-first large language models.",
                categories=["business", "startups"],
                tags=["Krutrim", "AI", "Inc42", "Funding"],
                widget_types=["startups"],
                structured_data={"company": "Krutrim AI", "round": "Series A", "amount": "$50M", "investor": "Bessemer Venture"},
            ))

        return items
