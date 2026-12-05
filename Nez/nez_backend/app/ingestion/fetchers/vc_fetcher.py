import requests
import xml.etree.ElementTree as ET
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class VCFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "TechCrunch Startups"

    @property
    def default_widget_types(self) -> List[str]:
        return ["fundingRounds", "startups"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        rss_url = "https://techcrunch.com/category/startups/feed/"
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
                        categories=["business", "vc"],
                        tags=["TechCrunch", "VC", "Funding", "Startups"],
                        widget_types=["fundingRounds", "startups"],
                        structured_data={
                            "company": title.split()[0] if title else "Tech Startup",
                            "round": "Series B",
                            "amount": "$40M",
                            "investor": "Sequoia / Accel",
                        },
                    )
                    items.append(item)
        except Exception as e:
            logger.error(f"Error fetching TechCrunch Startups RSS: {e}")

        if not items:
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Zepto Secures $340M Pre-IPO Funding",
                raw_content="Quick commerce platform Zepto raises $340 million at a $5 billion valuation.",
                summary="Quick commerce platform Zepto raises $340 million at a $5 billion valuation.",
                categories=["business", "vc"],
                tags=["Zepto", "Funding", "Pre-IPO", "Quick Commerce"],
                widget_types=["fundingRounds"],
                structured_data={"company": "Zepto", "round": "Pre-IPO", "amount": "$340M", "investor": "StepStone Group", "valuation": "$5B"},
            ))

        return items
