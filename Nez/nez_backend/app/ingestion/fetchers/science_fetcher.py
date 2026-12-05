import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class ScienceFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "ScienceDaily"

    @property
    def default_widget_types(self) -> List[str]:
        return ["learnToday", "scienceFacts"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        rss_url = "https://www.sciencedaily.com/rss/top/science.xml"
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
                        summary=desc.strip(),
                        original_url=link.strip(),
                        categories=["education", "science"],
                        tags=["Science", "Discovery", "Research", "ScienceDaily"],
                        widget_types=["learnToday", "scienceFacts"],
                        structured_data={"field": "Scientific Discovery", "fact": desc.strip() or title.strip()},
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching ScienceDaily RSS: {e}")

        if not items:
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Quantum Entanglement Teleportation",
                raw_content="Quantum entanglement allows particles to instantly influence each other regardless of distance.",
                summary="Quantum entanglement allows particles to instantly influence each other regardless of distance.",
                categories=["education", "science"],
                tags=["Physics", "Quantum", "ScienceDaily"],
                widget_types=["learnToday", "scienceFacts"],
                structured_data={"field": "Quantum Physics", "fact": "Quantum entanglement allows particles to instantly influence each other regardless of distance."},
            ))

        return items
