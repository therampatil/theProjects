import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class AIHeadlinesFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "TechCrunch AI"

    @property
    def default_widget_types(self) -> List[str]:
        return ["topHeadlines", "ai"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        feed_url = "https://techcrunch.com/category/artificial-intelligence/feed/"
        try:
            res = requests.get(feed_url, headers={"User-Agent": "NezApp/1.0"}, timeout=5)
            root = ET.fromstring(res.content)

            for entry in root.findall('./channel/item')[:8]:
                title = entry.find('title').text if entry.find('title') is not None else ""
                link = entry.find('link').text if entry.find('link') is not None else ""
                desc = entry.find('description').text if entry.find('description') is not None else ""

                if title:
                    item = RawIngestionItem(
                        source_name=self.source_name,
                        title=title.strip(),
                        raw_content=desc.strip(),
                        summary=desc.strip(),
                        original_url=link.strip(),
                        categories=["technology", "ai"],
                        tags=["AI", "TechCrunch", "LLM", "Machine Learning"],
                        widget_types=["topHeadlines", "ai"],
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching TechCrunch AI RSS: {e}")

        return items
