import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class FounderStoriesFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "YourStory"

    @property
    def default_widget_types(self) -> List[str]:
        return ["founderStories"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        rss_url = "https://yourstory.com/feed"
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
                        summary=desc.strip()[:250],
                        original_url=link.strip(),
                        categories=["business", "founderStories"],
                        tags=["YourStory", "Founders", "Entrepreneurship", "Startups"],
                        widget_types=["founderStories"],
                        structured_data={
                            "founder": title.split()[0] if title else "Startup Founder",
                            "company": "Indian Startup",
                            "story": desc.strip()[:200] or title.strip(),
                        },
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching YourStory RSS: {e}")

        if not items:
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Bhavish Aggarwal: Building Ola & Krutrim AI",
                raw_content="How Bhavish Aggarwal built Ola Mobility and is now scaling Krutrim AI as India's first AI unicorn.",
                summary="How Bhavish Aggarwal built Ola Mobility and is now scaling Krutrim AI as India's first AI unicorn.",
                categories=["business", "founderStories"],
                tags=["Ola", "Krutrim", "YourStory", "Bhavish Aggarwal"],
                widget_types=["founderStories"],
                structured_data={"founder": "Bhavish Aggarwal", "company": "Ola / Krutrim AI", "story": "Building India's first AI unicorn from the ground up."},
            ))

        return items
