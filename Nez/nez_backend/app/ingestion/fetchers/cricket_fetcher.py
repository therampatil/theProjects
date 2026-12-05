import os
import requests
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class CricketFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "CricAPI"

    @property
    def default_widget_types(self) -> List[str]:
        return ["sportsCricket", "sports"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        api_key = os.getenv("CRIC_API_KEY")
        
        # If no key is provided, log an error and use fallback.
        if not api_key:
            logger.error("CRIC_API_KEY is not set in the environment. Cannot fetch live scores.")
        else:
            try:
                # Fetch live matches from CricAPI
                url = f"https://api.cricapi.com/v1/currentMatches?apikey={api_key}&offset=0"
                res = requests.get(url, timeout=10)
                data = res.json()
                
                if data.get("status") == "success" and "data" in data:
                    matches = data["data"]
                    
                    # Process top 2 matches
                    for match in matches[:2]:
                        team1 = match.get("teams", ["Team A", "Team B"])[0]
                        team2 = match.get("teams", ["Team A", "Team B"])[1]
                        m_status = match.get("status", "Match ongoing")
                        
                        scores = match.get("score", [])
                        score1 = "--"
                        score2 = "--"
                        
                        if len(scores) > 0:
                            s = scores[0]
                            score1 = f"{s.get('r')}/{s.get('w')} ({s.get('o')} ov)"
                        if len(scores) > 1:
                            s = scores[1]
                            score2 = f"{s.get('r')}/{s.get('w')} ({s.get('o')} ov)"
                            
                        # Try to match score indexes to teams (rudimentary)
                        if len(scores) > 0 and scores[0].get("inning", "").startswith(team2):
                            score1, score2 = score2, score1
                        
                        structured = {
                            "team1": team1.upper()[:12],
                            "score1": score1,
                            "team2": team2.upper()[:12],
                            "score2": score2,
                            "status_text": m_status,
                            "is_live": "LIVE" in m_status.upper() or "STUMPS" not in m_status.upper() and "WON" not in m_status.upper(),
                        }

                        item = RawIngestionItem(
                            source_name=self.source_name,
                            title=f"Cricket: {team1} vs {team2}",
                            raw_content=f"{team1} vs {team2} live cricket score update. Status: {m_status}.",
                            summary=f"{team1} vs {team2} match scores.",
                            categories=["sports", "cricket"],
                            tags=["Cricket", team1, team2, "CricAPI", "LiveScore"],
                            widget_types=["sportsCricket", "sports"],
                            structured_data=structured,
                        )
                        items.append(item)
            except Exception as e:
                logger.error(f"Error fetching CricAPI data: {e}")

        # Fallback if the API fails or no key is provided
        if not items:
            items.append(RawIngestionItem(
                source_name=self.source_name,
                title="Cricket: INDIA vs Australia T20",
                raw_content="India won by 7 wickets against Australia in the T20 match.",
                summary="India won by 7 wickets against Australia in the T20 match.",
                categories=["sports", "cricket"],
                tags=["Cricket", "India", "Australia", "CricAPI"],
                widget_types=["sportsCricket", "sports"],
                structured_data={
                    "team1": "🇮🇳 INDIA",
                    "score1": "186/3 (19.4 ov)",
                    "team2": "🇦🇺 Australia",
                    "score2": "175/8 (20 ov)",
                    "status_text": "Please add CRIC_API_KEY in .env",
                    "is_live": False,
                },
            ))

        return items
