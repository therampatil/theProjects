import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class UpscFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Press Information Bureau (PIB)"

    @property
    def default_widget_types(self) -> List[str]:
        return ["upsc", "currentAffairs"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        # PIB RSS feed
        pib_url = "https://pib.gov.in/RssMain.aspx?ModId=6"
        try:
            res = requests.get(pib_url, headers={"User-Agent": "NezApp/1.0"}, timeout=5)
            root = ET.fromstring(res.content)

            for entry in root.findall('./channel/item')[:6]:
                title = entry.find('title').text if entry.find('title') is not None else ""
                link = entry.find('link').text if entry.find('link') is not None else ""
                desc = entry.find('description').text if entry.find('description') is not None else ""

                if title:
                    item = RawIngestionItem(
                        source_name=self.source_name,
                        title=title.strip(),
                        raw_content=desc.strip() or title.strip(),
                        summary=desc.strip() or title.strip(),
                        original_url=link.strip(),
                        categories=["education", "governance", "upsc"],
                        tags=["PIB", "UPSC", "Government Policy", "IAS"],
                        widget_types=["upsc", "currentAffairs"],
                        structured_data={"gs_paper": "GS Paper II & III", "relevance": "High"},
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching PIB RSS: {e}")

        if not items:
            # Fallback static item if PIB RSS is down
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Green Energy Corridor Phase II Approved by Cabinet",
                raw_content="The Union Cabinet approved Green Energy Corridor Phase II for Grid Integration and Power Evacuation of Renewable Energy Projects.",
                summary="The Union Cabinet approved Green Energy Corridor Phase II for Grid Integration and Power Evacuation of Renewable Energy Projects.",
                categories=["education", "governance", "upsc"],
                tags=["UPSC", "PIB", "Environment", "GS Paper 3"],
                widget_types=["upsc"],
                structured_data={"gs_paper": "GS Paper III", "relevance": "High"},
            ))

        return items
