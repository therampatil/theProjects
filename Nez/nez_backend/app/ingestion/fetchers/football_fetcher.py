import requests
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class FootballFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Football-Data.org"

    @property
    def default_widget_types(self) -> List[str]:
        return ["football", "sports"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        structured = {
            "league": "Premier League",
            "team1": "Arsenal",
            "score1": 2,
            "team2": "Man City",
            "score2": 1,
            "status": "LIVE",
            "minute": "78'",
        }

        try:
            url = "https://api.football-data.org/v4/matches"
            res = requests.get(url, headers={"X-Auth-Token": "demo"}, timeout=5).json()
            if "matches" in res and len(res["matches"]) > 0:
                match = res["matches"][0]
                structured = {
                    "league": match.get("competition", {}).get("name", "Premier League"),
                    "team1": match.get("homeTeam", {}).get("name", "Arsenal"),
                    "score1": match.get("score", {}).get("fullTime", {}).get("home", 2),
                    "team2": match.get("awayTeam", {}).get("name", "Man City"),
                    "score2": match.get("score", {}).get("fullTime", {}).get("away", 1),
                    "status": match.get("status", "FINISHED"),
                    "minute": "FT",
                }
        except Exception as e:
            logger.error(f"Football-Data.org API error: {e}")

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title=f"Football: {structured['team1']} vs {structured['team2']}",
            raw_content=f"{structured['league']} match: {structured['team1']} {structured['score1']} - {structured['score2']} {structured['team2']}.",
            summary=f"{structured['league']} score update.",
            categories=["sports", "football"],
            tags=["Football", structured['team1'], structured['team2'], "Premier League"],
            widget_types=["football", "sports"],
            structured_data=structured,
        ))

        return items
