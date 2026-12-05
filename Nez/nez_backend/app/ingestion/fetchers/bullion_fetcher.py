import logging
import requests
from typing import List
from bs4 import BeautifulSoup
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class BullionFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "GoodReturns Bullion Live"

    @property
    def default_widget_types(self) -> List[str]:
        return ["goldPrice", "silverPrice", "bullion"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
        bullion_rates = []

        # 1. Fetch live 1 Kg silver spot benchmark
        silver_rate = "₹2,35,000/kg"
        try:
            r_silv = requests.get("https://www.goodreturns.in/silver-rates/", headers=headers, timeout=5)
            if r_silv.status_code == 200:
                s_soup = BeautifulSoup(r_silv.text, "html.parser")
                for tr in s_soup.select("table tr"):
                    cols = [c.get_text(strip=True) for c in tr.find_all(["td", "th"])]
                    if len(cols) >= 2 and cols[0] == "1000":
                        silver_rate = f"{cols[1]}/kg"
                        break
        except Exception as e:
            logger.warning(f"Failed to fetch live silver rate: {e}")

        # 2. Fetch live city-by-city 24K Gold rates
        try:
            r_gold = requests.get("https://www.goodreturns.in/gold-rates/", headers=headers, timeout=5)
            if r_gold.status_code == 200:
                g_soup = BeautifulSoup(r_gold.text, "html.parser")
                for tr in g_soup.select("table tr"):
                    cols = [c.get_text(strip=True) for c in tr.find_all(["td", "th"])]
                    if len(cols) >= 2 and cols[0] in ["Delhi", "New Delhi", "Mumbai", "Chennai", "Bengaluru", "Bangalore", "Kolkata", "Hyderabad"]:
                        city = cols[0]
                        g24_raw = cols[1].replace("₹", "").replace(",", "").strip()
                        # If per 1 gram, convert to standard 10g rate
                        try:
                            val_1g = float(g24_raw)
                            val_10g = val_1g * 10 if val_1g < 30000 else val_1g
                            gold_str = f"₹{val_10g:,.0f}/10g"
                        except Exception:
                            gold_str = f"{cols[1]}/10g"

                        bullion_rates.append({
                            "city": city,
                            "gold_24k": gold_str,
                            "silver": silver_rate
                        })
        except Exception as e:
            logger.warning(f"Failed to scrape live gold rates: {e}")

        # Fallback if scraping is blocked
        if not bullion_rates:
            bullion_rates = [
                {"city": "New Delhi", "gold_24k": "₹1,50,370/10g", "silver": silver_rate},
                {"city": "Mumbai", "gold_24k": "₹1,50,220/10g", "silver": silver_rate},
                {"city": "Chennai", "gold_24k": "₹1,49,020/10g", "silver": silver_rate},
                {"city": "Bengaluru", "gold_24k": "₹1,50,220/10g", "silver": silver_rate},
            ]

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title="Gold & Silver Bullion Rates",
            raw_content="Daily 24K Gold and Silver spot rates across major Indian metro cities.",
            summary="Daily 24K Gold and Silver spot rates across major Indian metro cities.",
            categories=["finance", "bullion"],
            tags=["Gold", "Silver", "Bullion", "Rates", "Finance"],
            widget_types=["goldPrice", "silverPrice", "bullion"],
            structured_data={"rates": bullion_rates},
        ))

        return items

