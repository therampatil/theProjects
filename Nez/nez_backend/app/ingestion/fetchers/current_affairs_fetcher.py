import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class CurrentAffairsFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Reuters"

    @property
    def default_widget_types(self) -> List[str]:
        return ["currentAffairs"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        # Reuters World News RSS
        rss_url = "https://news.google.com/rss/headlines/section/topic/WORLD"
        try:
            res = requests.get(rss_url, headers={"User-Agent": "NezApp/1.0"}, timeout=5)
            root = ET.fromstring(res.content)

            for entry in root.findall('./channel/item')[:6]:
                raw_title = entry.find('title').text if entry.find('title') is not None else ""
                link = entry.find('link').text if entry.find('link') is not None else ""

                if " - " in raw_title:
                    headline, source = raw_title.rsplit(" - ", 1)
                else:
                    headline, source = raw_title, "Reuters"

                if headline:
                    item = RawIngestionItem(
                        source_name=source.strip() or self.source_name,
                        title=headline.strip(),
                        raw_content=headline.strip(),
                        summary=headline.strip(),
                        original_url=link.strip(),
                        categories=["news", "current_affairs"],
                        tags=["Global", "Politics", "Economy", "World News"],
                        widget_types=["currentAffairs"],
                        structured_data={"headline": headline.strip(), "source": source.strip()},
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching Reuters RSS: {e}")

        return items
