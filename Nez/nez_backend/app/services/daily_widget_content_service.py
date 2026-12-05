import logging
from typing import List, Optional
from app.core.database import SessionLocal
from app.models.centralized_content import CentralizedContent

from app.schemas.daily_widget_content_schema import (
    CryptoResponse, CryptoItem,
    BullionResponse, BullionItem,
    WatchlistResponse, WatchlistItem,
    SpaceTechResponse, ScienceFactResponse, DidYouKnowResponse,
    FootballScoreResponse,
    InternshipResponse, InternshipItem,
    MorningWishResponse,
    VCRoundResponse, VCRoundItem,
    MovieRecResponse, MovieRecItem,
    WeatherAqiResponse,
    MarketTickerItem, MarketTickersResponse,
    StartupDealItem, StartupDealsResponse,
    QuizOptionItem, UpscQuizResponse, UpscDailyResponse,
    QuizQuestionItem, DailyQuizResponse,
    DailyQuoteResponse,
    SportsScoreResponse,
    JobAlertItem, JobAlertsResponse,
    AllWidgetsContentResponse,
    LearnTodayResponse,
    MoviesOttResponse, MovieOttItem,
    CurrentAffairsResponse, CurrentAffairsItem,
    FounderStoryResponse,
    GovtExamsResponse, GovtExamItem,
)

logger = logging.getLogger(__name__)


def _query_latest_content(widget_type: str, source_name: str = None) -> Optional[CentralizedContent]:
    with SessionLocal() as db:
        try:
            from sqlalchemy import cast, String
            query = db.query(CentralizedContent)
            if source_name:
                query = query.filter(CentralizedContent.source_name == source_name)
            
            # String casting works across PostgreSQL JSON/JSONB and SQLite
            query = query.filter(
                cast(CentralizedContent.widget_types, String).contains(f'"{widget_type}"')
            )
            return query.order_by(CentralizedContent.fetched_at.desc()).first()
        except Exception as e:
            logger.warning(f"Error querying centralized content for {widget_type}: {e}")
            return None


import time
import requests

KNOWN_CITIES = {
    "new delhi": (28.6139, 77.2090),
    "delhi": (28.6139, 77.2090),
    "mumbai": (19.0760, 72.8777),
    "bengaluru": (12.9716, 77.5946),
    "bangalore": (12.9716, 77.5946),
    "hyderabad": (17.3850, 78.4867),
    "chennai": (13.0827, 80.2707),
    "kolkata": (22.5726, 88.3639),
    "pune": (18.5204, 73.8567),
    "ahmedabad": (23.0225, 72.5714),
    "jaipur": (26.9124, 75.7873),
    "lucknow": (26.8467, 80.9462),
    "chandigarh": (30.7333, 76.7794),
    "surat": (21.1702, 72.8311),
    "kochi": (9.9312, 76.2673),
    "london": (51.5074, -0.1278),
    "new york": (40.7128, -74.0060),
    "san francisco": (37.7749, -122.4194),
    "dubai": (25.2048, 55.2708),
    "singapore": (1.3521, 103.8198),
}

_WEATHER_CACHE = {}
_CRICKET_CACHE = {"timestamp": 0, "data": None}
_MARKETS_CACHE = {"timestamp": 0, "data": None}
_WATCHLIST_CACHE = {"timestamp": 0, "data": None}
_BULLION_CACHE = {"timestamp": 0, "data": None}
_GOVT_EXAMS_CACHE = {"timestamp": 0, "data": None}
_INTERNSHIP_CACHE = {"timestamp": 0, "data": None}


def _map_wmo_code(code: int) -> str:
    if code == 0: return "Sunny & Clear"
    if code in (1, 2): return "Mainly Clear"
    if code == 3: return "Overcast"
    if code in (45, 48): return "Foggy"
    if code in (51, 53, 55): return "Drizzle"
    if code in (61, 63, 65): return "Rain"
    if code in (66, 67): return "Freezing Rain"
    if code in (71, 73, 75, 77): return "Snow"
    if code in (80, 81, 82): return "Rain Showers"
    if code in (85, 86): return "Snow Showers"
    if code >= 95: return "Thunderstorm"
    return "Clear"


def _map_aqi(aqi_val: int) -> str:
    if aqi_val <= 50: return "Good"
    if aqi_val <= 100: return "Moderate"
    if aqi_val <= 150: return "Unhealthy for Sensitive"
    if aqi_val <= 200: return "Unhealthy"
    return "Very Unhealthy"


def get_live_weather_aqi(lat: float = None, lon: float = None, city: str = None) -> WeatherAqiResponse:
    resolved_lat, resolved_lon = None, None
    city_name = city.strip() if city and city.strip() else None

    # 1. If an explicit city is provided, ALWAYS resolve coordinates for that city
    if city_name:
        coords = KNOWN_CITIES.get(city_name.lower())
        if coords:
            resolved_lat, resolved_lon = coords
            city_name = city_name.title()
        else:
            # Dynamic geocoding fallback for any city in India or globally
            try:
                geo_url = f"https://geocoding-api.open-meteo.com/v1/search?name={city_name}&count=1&language=en&format=json"
                g_res = requests.get(geo_url, timeout=2.5).json()
                if "results" in g_res and len(g_res["results"]) > 0:
                    r0 = g_res["results"][0]
                    resolved_lat = r0["latitude"]
                    resolved_lon = r0["longitude"]
                    city_name = r0.get("name", city_name)
            except Exception:
                pass

    # 2. If no city was requested, use provided GPS coordinates
    if resolved_lat is None or resolved_lon is None:
        if lat is not None and lon is not None:
            resolved_lat, resolved_lon = lat, lon
            if not city_name:
                city_name = "My Location"
        else:
            resolved_lat, resolved_lon = 28.6139, 77.2090  # Default New Delhi
            city_name = "New Delhi"

    cache_key = (city_name.lower(), round(resolved_lat, 2), round(resolved_lon, 2))
    now = time.time()
    if cache_key in _WEATHER_CACHE:
        cached_time, cached_res = _WEATHER_CACHE[cache_key]
        if now - cached_time < 600:
            return cached_res


    try:
        w_url = f"https://api.open-meteo.com/v1/forecast?latitude={resolved_lat}&longitude={resolved_lon}&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto"
        w_res = requests.get(w_url, timeout=3).json()
        
        current_temp = w_res['current']['temperature_2m']
        w_code = w_res['current']['weather_code']
        max_temp = w_res['daily']['temperature_2m_max'][0]
        min_temp = w_res['daily']['temperature_2m_min'][0]
        condition = _map_wmo_code(w_code)

        # Air Quality API
        aqi_url = f"https://air-quality-api.open-meteo.com/v1/air-quality?latitude={resolved_lat}&longitude={resolved_lon}&current=us_aqi,european_aqi,pm2_5,pm10"
        current_aqi = 115
        aqi_status = "Moderate"
        pollutant = "PM2.5 primary pollutant"
        try:
            a_res = requests.get(aqi_url, timeout=3).json()
            curr = a_res.get('current', {})
            val = curr.get('us_aqi') or curr.get('european_aqi')
            if val is not None:
                current_aqi = int(val)
                aqi_status = _map_aqi(current_aqi)
            pm25 = curr.get('pm2_5')
            if pm25:
                pollutant = f"PM2.5: {round(pm25, 1)} µg/m³"
        except Exception:
            pass

        result = WeatherAqiResponse(
            temperature=f"{int(round(current_temp))}°C",
            condition=condition,
            high_low=f"H: {int(round(max_temp))}° L: {int(round(min_temp))}°",
            city=city_name,
            aqi=current_aqi,
            aqi_status=aqi_status,
            pollutant=pollutant,
        )
        _WEATHER_CACHE[cache_key] = (now, result)
        return result
    except Exception as e:
        logger.warning(f"Live weather fetch failed: {e}. Falling back to DB/default.")

    content = _query_latest_content("weather")
    if content and content.structured_data:
        sd = content.structured_data
        return WeatherAqiResponse(
            temperature=sd.get("temperature", "28°C"),
            condition=sd.get("condition", "Sunny & Clear"),
            high_low=sd.get("high_low", "H: 32° L: 22°"),
            city=sd.get("city", city_name),
            aqi=sd.get("aqi", 115),
            aqi_status=sd.get("aqi_status", "Moderate"),
            pollutant=sd.get("pollutant", "PM2.5 primary pollutant"),
        )
    return WeatherAqiResponse(
        temperature="28°C", condition="Clear", high_low="H: 32° L: 22°",
        city=city_name, aqi=115, aqi_status="Moderate", pollutant="PM2.5 primary pollutant"
    )


def get_live_market_tickers() -> MarketTickersResponse:
    global _MARKETS_CACHE
    now = time.time()
    if _MARKETS_CACHE["data"] and now - _MARKETS_CACHE["timestamp"] < 180:
        return _MARKETS_CACHE["data"]

    # 1. Live Yahoo Finance for Indian market indices
    headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
    tickers = []
    indices = [
        ("^NSEI", "NIFTY 50"),
        ("^BSESN", "SENSEX"),
        ("^NSEBANK", "BANK NIFTY"),
    ]
    for sym, name in indices:
        try:
            url = f"https://query1.finance.yahoo.com/v8/finance/chart/{sym}"
            res = requests.get(url, headers=headers, timeout=3.5).json()
            meta = res["chart"]["result"][0]["meta"]
            price = meta.get("regularMarketPrice")
            prev = meta.get("previousClose")
            if price and prev:
                change = price - prev
                pct = (change / prev) * 100
                tickers.append(MarketTickerItem(
                    symbol=name,
                    value=f"{price:,.2f}",
                    change_pct=f"{pct:+.2f}%",
                    is_positive=pct >= 0,
                ))
        except Exception:
            pass

    if len(tickers) >= 2:
        res = MarketTickersResponse(tickers=tickers)
        _MARKETS_CACHE = {"timestamp": now, "data": res}
        return res

    # 2. Database query fallback
    content = _query_latest_content("stockMarket")
    if content and content.structured_data and "tickers" in content.structured_data:
        tickers = [MarketTickerItem(**t) for t in content.structured_data["tickers"]]
        res = MarketTickersResponse(tickers=tickers)
        _MARKETS_CACHE = {"timestamp": now, "data": res}
        return res

    return MarketTickersResponse(tickers=[
        MarketTickerItem(symbol="NIFTY 50", value="24,850.30", change_pct="+0.65%", is_positive=True),
        MarketTickerItem(symbol="SENSEX", value="81,520.10", change_pct="+0.52%", is_positive=True),
        MarketTickerItem(symbol="BANK NIFTY", value="51,240.80", change_pct="-0.18%", is_positive=False),
    ])



def get_startup_funding_deals() -> StartupDealsResponse:
    content = _query_latest_content("startups", source_name="Inc42")
    if content and content.structured_data:
        sd = content.structured_data
        deals = [StartupDealItem(
            company=sd.get("company", "Krutrim AI"),
            round=sd.get("round", "Series A"),
            amount=sd.get("amount", "$50M"),
            investor=sd.get("investor", "Bessemer Venture")
        )]
        return StartupDealsResponse(deals=deals)
    
    return StartupDealsResponse(deals=[
        StartupDealItem(company="Krutrim AI", round="Series A", amount="$50M", investor="Bessemer Venture")
    ])


def get_daily_upsc_quiz() -> UpscQuizResponse:
    content = _query_latest_content("upscQuiz", source_name="Internal AI Generator")
    if content and content.structured_data:
        sd = content.structured_data
        options = [QuizOptionItem(**opt) for opt in sd.get("options", [])]
        return UpscQuizResponse(
            question=sd.get("question", "What is the primary objective of Green Energy Corridor Phase II?"),
            options=options,
            explanation=sd.get("explanation")
        )
    return UpscQuizResponse(
        question="Which Indian state recently launched the 'Green Energy Corridor II' project for renewable energy integration?",
        options=[
            QuizOptionItem(label="A) Gujarat", is_correct=False),
            QuizOptionItem(label="B) Tamil Nadu", is_correct=False),
            QuizOptionItem(label="C) Rajasthan", is_correct=True),
            QuizOptionItem(label="D) Maharashtra", is_correct=False),
        ],
        explanation="Rajasthan initiated the Green Energy Corridor Phase II project."
    )


def get_daily_5_quiz() -> DailyQuizResponse:
    q_pool = [
        QuizQuestionItem(
            category="CURRENT AFFAIRS",
            question="Which Indian state recently launched the Green Energy Corridor Phase II project for renewable energy integration?",
            options=[
                QuizOptionItem(label="A) Gujarat", is_correct=False),
                QuizOptionItem(label="B) Tamil Nadu", is_correct=False),
                QuizOptionItem(label="C) Rajasthan", is_correct=True),
                QuizOptionItem(label="D) Maharashtra", is_correct=False),
            ],
            explanation="Rajasthan initiated the Green Energy Corridor Phase II project to evacuate 13 GW of renewable power into the national grid.",
        ),
        QuizQuestionItem(
            category="SCIENCE & ASTRONOMY",
            question="Which space agency developed the James Webb Space Telescope (JWST) in primary partnership with ESA and CSA?",
            options=[
                QuizOptionItem(label="A) ISRO", is_correct=False),
                QuizOptionItem(label="B) NASA", is_correct=True),
                QuizOptionItem(label="C) Roscosmos", is_correct=False),
                QuizOptionItem(label="D) JAXA", is_correct=False),
            ],
            explanation="NASA led JWST development as its flagship astrophysics mission alongside European and Canadian space agencies.",
        ),
        QuizQuestionItem(
            category="INDIAN POLITY",
            question="Which Article of the Indian Constitution directs the state to secure a Uniform Civil Code (UCC) for all citizens?",
            options=[
                QuizOptionItem(label="A) Article 40", is_correct=False),
                QuizOptionItem(label="B) Article 44", is_correct=True),
                QuizOptionItem(label="C) Article 48", is_correct=False),
                QuizOptionItem(label="D) Article 50", is_correct=False),
            ],
            explanation="Article 44 in Part IV (Directive Principles of State Policy) directs the state to endeavor to secure a Uniform Civil Code.",
        ),
        QuizQuestionItem(
            category="ECONOMICS & FINANCE",
            question="What is the benchmark interest rate at which the Reserve Bank of India (RBI) lends short-term funds to commercial banks?",
            options=[
                QuizOptionItem(label="A) Reverse Repo Rate", is_correct=False),
                QuizOptionItem(label="B) Repo Rate", is_correct=True),
                QuizOptionItem(label="C) Cash Reserve Ratio (CRR)", is_correct=False),
                QuizOptionItem(label="D) Statutory Liquidity Ratio (SLR)", is_correct=False),
            ],
            explanation="The Repo Rate (Repurchasing Option) is the benchmark policy interest rate set by the RBI Monetary Policy Committee.",
        ),
        QuizQuestionItem(
            category="ENVIRONMENT & GEOGRAPHY",
            question="Under which international convention are globally important wetlands designated to protect waterbird habitats and biodiversity?",
            options=[
                QuizOptionItem(label="A) Ramsar Convention", is_correct=True),
                QuizOptionItem(label="B) Kyoto Protocol", is_correct=False),
                QuizOptionItem(label="C) Paris Agreement", is_correct=False),
                QuizOptionItem(label="D) Basel Convention", is_correct=False),
            ],
            explanation="The Ramsar Convention on Wetlands was signed in Ramsar, Iran in 1971 to promote conservation and sustainable wetland usage.",
        ),
    ]
    return DailyQuizResponse(questions=q_pool)



def get_daily_quote() -> DailyQuoteResponse:
    content = _query_latest_content("quote")
    if content:
        return DailyQuoteResponse(quote=content.summary or content.title, author=content.source_name)
    return DailyQuoteResponse(quote="Focus on being productive instead of busy.", author="Tim Ferriss")


def get_daily_motivation() -> DailyQuoteResponse:
    return get_daily_quote()


def get_sports_scores() -> SportsScoreResponse:
    global _CRICKET_CACHE
    now = time.time()
    if _CRICKET_CACHE["data"] and now - _CRICKET_CACHE["timestamp"] < 90:
        return _CRICKET_CACHE["data"]

    # 1. Primary: Cricbuzz Mobile API (Live real-time cricket matches)
    try:
        r = requests.get(
            "https://m.cricbuzz.com/api/home",
            headers={"User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X)"},
            timeout=3.5,
        )
        if r.status_code == 200:
            data = r.json()
            matches = data.get("matches", [])
            for m in matches:
                info = m.get("match", {}).get("matchInfo", {})
                score = m.get("match", {}).get("matchScore", {})
                team1 = info.get("team1", {}).get("teamSName") or info.get("team1", {}).get("teamName", "Team 1")
                team2 = info.get("team2", {}).get("teamSName") or info.get("team2", {}).get("teamName", "Team 2")
                status = info.get("status") or info.get("stateTitle") or info.get("shortStatus", "Match Update")
                state = info.get("state", "")

                s1_data = score.get("team1Score", {}).get("inngs1", {})
                s1 = f"{s1_data.get('runs', 0)}/{s1_data.get('wickets', 0)} ({s1_data.get('overs', 0)} ov)" if s1_data else "Yet to bat"
                s2_data = score.get("team2Score", {}).get("inngs1", {})
                s2 = f"{s2_data.get('runs', 0)}/{s2_data.get('wickets', 0)} ({s2_data.get('overs', 0)} ov)" if s2_data else "Yet to bat"

                is_live = state.lower() in ("in progress", "live")
                res = SportsScoreResponse(
                    team1=team1[:12],
                    score1=s1,
                    team2=team2[:12],
                    score2=s2,
                    status_text=status,
                    is_live=is_live,
                )
                _CRICKET_CACHE = {"timestamp": now, "data": res}
                return res
    except Exception as e:
        logger.warning(f"Cricbuzz live score fetch failed: {e}. Trying secondary fallback.")

    # 2. Secondary: ESPN Cricinfo Live RSS Feed
    try:
        import xml.etree.ElementTree as ET
        r = requests.get(
            "https://static.cricinfo.com/rss/livescores.xml",
            headers={"User-Agent": "Mozilla/5.0"},
            timeout=3.0,
        )
        if r.status_code == 200:
            root = ET.fromstring(r.text)
            for item in root.findall(".//item")[:2]:
                title = item.find("title").text if item.find("title") is not None else ""
                desc = item.find("description").text if item.find("description") is not None else ""
                if " v " in title:
                    parts = title.split(" v ")
                    team1_part = parts[0].strip()
                    team2_part = parts[1].strip()
                    res = SportsScoreResponse(
                        team1=team1_part[:12],
                        score1="Match in progress",
                        team2=team2_part[:12],
                        score2="",
                        status_text=desc[:40] if desc else "Live match update",
                        is_live="*" in title,
                    )
                    _CRICKET_CACHE = {"timestamp": now, "data": res}
                    return res
    except Exception as e:
        logger.warning(f"ESPN Cricinfo live score fetch failed: {e}")

    # 3. Fallback to DB or default
    content = _query_latest_content("sportsCricket")
    if content and content.structured_data:
        sd = content.structured_data
        res = SportsScoreResponse(
            team1=sd.get("team1", "🇮🇳 INDIA"),
            score1=sd.get("score1", "186/3 (19.4 ov)"),
            team2=sd.get("team2", "🇦🇺 Australia"),
            score2=sd.get("score2", "175/8 (20 ov)"),
            status_text=sd.get("status_text", "IND WON BY 7 WKS"),
            is_live=sd.get("is_live", False),
        )
        _CRICKET_CACHE = {"timestamp": now, "data": res}
        return res

    return SportsScoreResponse(
        team1="🇮🇳 INDIA",
        score1="186/3 (19.4 ov)",
        team2="🇦🇺 Australia",
        score2="175/8 (20 ov)",
        status_text="IND WON BY 7 WKS",
        is_live=False,
    )


def get_job_hiring_alerts() -> JobAlertsResponse:
    content = _query_latest_content("jobAlerts", source_name="Remotive Jobs")
    if content and content.structured_data and "jobs" in content.structured_data:
        jobs = [JobAlertItem(**j) for j in content.structured_data["jobs"]]
        return JobAlertsResponse(jobs=jobs)
    return JobAlertsResponse(jobs=[
        JobAlertItem(role="Senior AI Engineer", company="Google India", location="Bengaluru / Remote", salary="₹35 - 50 LPA")
    ])


def get_founder_stories() -> FounderStoryResponse:
    content = _query_latest_content("founderStories", source_name="YourStory")
    if content and content.structured_data:
        sd = content.structured_data
        return FounderStoryResponse(
            founder=sd.get("founder", "Bhavish Aggarwal"),
            company=sd.get("company", "Ola / Krutrim AI"),
            story=sd.get("story", content.summary or content.title),
            source=content.source_name or "YourStory",
            url=content.original_url
        )
    return FounderStoryResponse(
        founder="Bhavish Aggarwal", company="Ola / Krutrim",
        story="Building India's first AI unicorn from the ground up.",
        source="YourStory",
        url="https://yourstory.com"
    )


def get_govt_exams() -> GovtExamsResponse:
    global _GOVT_EXAMS_CACHE
    now = time.time()
    if _GOVT_EXAMS_CACHE["data"] and now - _GOVT_EXAMS_CACHE["timestamp"] < 1800:
        return _GOVT_EXAMS_CACHE["data"]

    # 1. Live Google News Exam RSS Feed
    try:
        import xml.etree.ElementTree as ET
        rss_url = "https://news.google.com/rss/search?q=UPSC+SSC+IBPS+exam+notification+admit+card&hl=en-IN&gl=IN&ceid=IN:en"
        r = requests.get(rss_url, headers={"User-Agent": "Mozilla/5.0"}, timeout=4)
        if r.status_code == 200:
            root = ET.fromstring(r.content)
            exams = []
            for item in root.findall('./channel/item')[:4]:
                title = item.find('title').text if item.find('title') is not None else ''
                link = item.find('link').text if item.find('link') is not None else ''
                pub_date = item.find('pubDate').text if item.find('pubDate') is not None else ''

                if " - " in title:
                    headline, source = title.rsplit(" - ", 1)
                else:
                    headline, source = title, "Employment News"

                date_str = pub_date[:11] if pub_date else "Active"
                status = "Admit Card Out" if "admit card" in headline.lower() else "Notification Active"
                if "result" in headline.lower():
                    status = "Result Declared"
                elif "schedule" in headline.lower() or "date" in headline.lower():
                    status = "Exam Date Live"

                exams.append(GovtExamItem(
                    title=headline.strip(),
                    status=status,
                    date=date_str,
                    source=source.strip(),
                    url=link.strip(),
                ))
            if exams:
                res = GovtExamsResponse(exams=exams)
                _GOVT_EXAMS_CACHE = {"timestamp": now, "data": res}
                return res
    except Exception as e:
        logger.warning(f"Live govt exam fetch failed: {e}")

    # 2. Database query fallback
    content = _query_latest_content("govtExams")
    if content and content.structured_data:
        sd = content.structured_data
        exams_list = sd.get("exams", [sd]) if isinstance(sd, dict) else [sd]
        exams = [GovtExamItem(**e) for e in exams_list if isinstance(e, dict) and "title" in e]
        if exams:
            res = GovtExamsResponse(exams=exams)
            _GOVT_EXAMS_CACHE = {"timestamp": now, "data": res}
            return res

    return GovtExamsResponse(exams=[
        GovtExamItem(title="UPSC CSE Prelims 2026", status="Notification Active", date="24 May 2026", source="UPSC", url="https://upsc.gov.in"),
        GovtExamItem(title="SSC CGL Tier-1", status="Admit Card Available", date="18 Sep 2026", source="SSC", url="https://ssc.nic.in"),
        GovtExamItem(title="IBPS PO Prelims", status="Application Live", date="12 Oct 2026", source="IBPS", url="https://ibps.in"),
    ])



def get_current_affairs() -> CurrentAffairsResponse:
    with SessionLocal() as db:
        items = (
            db.query(CentralizedContent)
            .filter(CentralizedContent.source_name == "Reuters")
            .order_by(CentralizedContent.fetched_at.desc())
            .limit(4)
            .all()
        )
        if items:
            articles = [CurrentAffairsItem(headline=c.title, source=c.source_name, url=c.original_url) for c in items]
            return CurrentAffairsResponse(articles=articles)
    return CurrentAffairsResponse(articles=[
        CurrentAffairsItem(headline="Global summit on climate change concludes with new targets", source="Reuters", url="https://reuters.com")
    ])


def get_movies_ott() -> MoviesOttResponse:
    content = _query_latest_content("moviesOtt", source_name="JustWatch")
    if not content:
        content = _query_latest_content("moviesOtt")

    if content and content.structured_data and "movies" in content.structured_data:
        movies = []
        for m in content.structured_data["movies"]:
            movies.append(MovieOttItem(
                title=m.get("title", "Untitled"),
                platform=m.get("platform", "OTT Streaming"),
                genre=m.get("genre", "Entertainment"),
                release_date=m.get("release_date"),
                release_type=m.get("release_type", "New OTT Release"),
                language=m.get("language"),
                poster_url=m.get("poster_url"),
                synopsis=m.get("synopsis"),
                imdb_rating=m.get("imdb_rating"),
                source=m.get("source", content.source_name or "JustWatch"),
                url=m.get("url", content.original_url or "https://www.justwatch.com/in/new")
            ))
        return MoviesOttResponse(movies=movies)

    return MoviesOttResponse(movies=[
        MovieOttItem(
            title="Dune: Part Two",
            platform="JioCinema / Prime Video",
            genre="Sci-Fi / Adventure",
            release_date="Recently Released",
            release_type="New OTT Release",
            language="English / Hindi",
            synopsis="Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.",
            imdb_rating="8.5/10",
            source="JustWatch",
            url="https://www.justwatch.com/in/movie/dune-part-two"
        ),
        MovieOttItem(
            title="Panchayat Season 3",
            platform="Amazon Prime Video",
            genre="Comedy-Drama",
            release_date="Recently Released",
            release_type="New OTT Release",
            language="Hindi",
            synopsis="Abhishek, an engineering graduate, navigates local village politics and challenges as secretary of Phulera panchayat.",
            imdb_rating="8.9/10",
            source="JustWatch",
            url="https://www.justwatch.com/in/tv-show/panchayat"
        )
    ])


def get_learn_today() -> LearnTodayResponse:
    content = _query_latest_content("learnToday", source_name="ScienceDaily")
    if not content:
        content = _query_latest_content("learnToday", source_name="Wikipedia")
    
    if content:
        return LearnTodayResponse(
            title=content.title,
            fact=content.summary or content.raw_content,
            source=content.source_name,
            url=content.original_url
        )
    return LearnTodayResponse(
        title="Did you know?",
        fact="Honey never spoils. Archaeologists have found pots of honey in ancient Egyptian tombs that are over 3,000 years old.",
        source="Wikipedia",
        url="https://en.wikipedia.org"
    )


def get_crypto_prices() -> CryptoResponse:
    content = _query_latest_content("cryptoPrices", source_name="CoinGecko")
    if content and content.structured_data and "cryptos" in content.structured_data:
        cryptos = [CryptoItem(**c) for c in content.structured_data["cryptos"]]
        return CryptoResponse(cryptos=cryptos)
    return CryptoResponse(cryptos=[
        CryptoItem(symbol="BTC", name="Bitcoin", price="$67,450", change="+1.4%", is_positive=True)
    ])


def get_bullion_rates() -> BullionResponse:
    global _BULLION_CACHE
    now = time.time()
    if _BULLION_CACHE["data"] and now - _BULLION_CACHE["timestamp"] < 900:
        return _BULLION_CACHE["data"]

    # 1. Live GoodReturns scraping
    try:
        from bs4 import BeautifulSoup
        headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
        silver_rate = "₹2,35,000/kg"
        try:
            r_silv = requests.get("https://www.goodreturns.in/silver-rates/", headers=headers, timeout=4)
            if r_silv.status_code == 200:
                s_soup = BeautifulSoup(r_silv.text, "html.parser")
                for tr in s_soup.select("table tr"):
                    cols = [c.get_text(strip=True) for c in tr.find_all(["td", "th"])]
                    if len(cols) >= 2 and cols[0] == "1000":
                        silver_rate = f"{cols[1]}/kg"
                        break
        except Exception:
            pass

        r_gold = requests.get("https://www.goodreturns.in/gold-rates/", headers=headers, timeout=4)
        rates = []
        if r_gold.status_code == 200:
            g_soup = BeautifulSoup(r_gold.text, "html.parser")
            for tr in g_soup.select("table tr"):
                cols = [c.get_text(strip=True) for c in tr.find_all(["td", "th"])]
                if len(cols) >= 2 and cols[0] in ["Delhi", "New Delhi", "Mumbai", "Chennai", "Bengaluru", "Bangalore"]:
                    city = cols[0]
                    g24_raw = cols[1].replace("₹", "").replace(",", "").strip()
                    try:
                        val_1g = float(g24_raw)
                        val_10g = val_1g * 10 if val_1g < 30000 else val_1g
                        gold_str = f"₹{val_10g:,.0f}/10g"
                    except Exception:
                        gold_str = f"{cols[1]}/10g"
                    rates.append(BullionItem(city=city, gold_24k=gold_str, silver=silver_rate))
        if rates:
            res = BullionResponse(rates=rates)
            _BULLION_CACHE = {"timestamp": now, "data": res}
            return res
    except Exception as e:
        logger.warning(f"Live bullion fetch failed: {e}")

    # 2. Database query fallback
    content = _query_latest_content("goldPrice")
    if content and content.structured_data and "rates" in content.structured_data:
        rates = [BullionItem(**r) for r in content.structured_data["rates"]]
        res = BullionResponse(rates=rates)
        _BULLION_CACHE = {"timestamp": now, "data": res}
        return res

    return BullionResponse(rates=[
        BullionItem(city="New Delhi", gold_24k="₹1,50,370/10g", silver="₹2,35,000/kg"),
        BullionItem(city="Mumbai", gold_24k="₹1,50,220/10g", silver="₹2,35,000/kg"),
        BullionItem(city="Chennai", gold_24k="₹1,49,020/10g", silver="₹2,35,000/kg"),
    ])


def get_watchlist() -> WatchlistResponse:
    global _WATCHLIST_CACHE
    now = time.time()
    if _WATCHLIST_CACHE["data"] and now - _WATCHLIST_CACHE["timestamp"] < 180:
        return _WATCHLIST_CACHE["data"]

    # 1. Live Yahoo Finance for Indian watchlist equities
    try:
        headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
        stocks = []
        stocks_to_fetch = [
            ("RELIANCE.NS", "RELIANCE"),
            ("TCS.NS", "TCS"),
            ("HDFCBANK.NS", "HDFCBANK"),
        ]
        for sym, name in stocks_to_fetch:
            try:
                url = f"https://query1.finance.yahoo.com/v8/finance/chart/{sym}"
                res = requests.get(url, headers=headers, timeout=3.5).json()
                meta = res["chart"]["result"][0]["meta"]
                price = meta.get("regularMarketPrice")
                prev = meta.get("previousClose")
                if price and prev:
                    change = price - prev
                    pct = (change / prev) * 100
                    stocks.append(WatchlistItem(
                        symbol=name,
                        price=f"₹{price:,.2f}",
                        change=f"{pct:+.2f}%",
                        is_positive=pct >= 0,
                    ))
            except Exception:
                pass
        if stocks:
            res = WatchlistResponse(stocks=stocks)
            _WATCHLIST_CACHE = {"timestamp": now, "data": res}
            return res
    except Exception as e:
        logger.warning(f"Live watchlist fetch failed: {e}")

    # 2. Database query fallback
    content = _query_latest_content("stockWatchlist")
    if content and content.structured_data and "stocks" in content.structured_data:
        stocks = [WatchlistItem(**s) for s in content.structured_data["stocks"]]
        res = WatchlistResponse(stocks=stocks)
        _WATCHLIST_CACHE = {"timestamp": now, "data": res}
        return res

    return WatchlistResponse(stocks=[
        WatchlistItem(symbol="RELIANCE", price="₹1,218.00", change="+2.66%", is_positive=True),
        WatchlistItem(symbol="TCS", price="₹2,100.00", change="-0.68%", is_positive=False),
        WatchlistItem(symbol="HDFCBANK", price="₹711.45", change="+0.94%", is_positive=True),
    ])



def get_space_tech() -> SpaceTechResponse:
    content = _query_latest_content("spaceTech")
    if content and content.structured_data:
        sd = content.structured_data
        return SpaceTechResponse(
            agency=sd.get("agency", "NASA"),
            mission=sd.get("mission", content.title),
            date=sd.get("date", "Today"),
            description=sd.get("description", content.summary or content.raw_content)
        )
    return SpaceTechResponse(
        agency="ISRO", mission="Gaganyaan Mission (Test Flight)", date="Upcoming",
        description="India's first human spaceflight mission aiming to send astronauts to Low Earth Orbit."
    )


def get_science_facts() -> ScienceFactResponse:
    content = _query_latest_content("scienceFacts", source_name="ScienceDaily")
    if content and content.structured_data:
        sd = content.structured_data
        return ScienceFactResponse(
            field=sd.get("field", "Quantum Physics"),
            fact=sd.get("fact", content.summary or content.title)
        )
    return ScienceFactResponse(
        field="Quantum Physics",
        fact="Quantum entanglement allows particles to instantly influence each other regardless of distance."
    )


def get_did_you_know() -> DidYouKnowResponse:
    content = _query_latest_content("didYouKnow", source_name="Wikipedia")
    if content:
        url = None
        if content.structured_data:
            url = content.structured_data.get("url")
        return DidYouKnowResponse(trivia=content.summary or content.raw_content or content.title, url=url)
    return DidYouKnowResponse(trivia="Honey never spoils. Archaeologists have found 3,000-year-old edible honey in tombs!")





def get_internships() -> InternshipResponse:
    global _INTERNSHIP_CACHE
    now = time.time()
    if _INTERNSHIP_CACHE["data"] and now - _INTERNSHIP_CACHE["timestamp"] < 1800:
        return _INTERNSHIP_CACHE["data"]

    # 1. Live Jobicy API
    try:
        url = "https://jobicy.com/api/v2/remote-jobs?count=6&tag=internship"
        headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
        res = requests.get(url, headers=headers, timeout=5).json()
        jobs = res.get("jobs", [])
        internships = []
        for j in jobs[:4]:
            role = j.get("jobTitle", "Intern")
            company = j.get("companyName", "Company")
            min_sal = j.get("annualSalaryMin")
            stipend = f"${min_sal:,.0f}/yr" if min_sal else "Paid Stipend"
            internships.append(InternshipItem(
                role=role[:30],
                company=company[:20],
                stipend=stipend,
                duration="3-6 Months",
            ))
        if internships:
            res = InternshipResponse(internships=internships)
            _INTERNSHIP_CACHE = {"timestamp": now, "data": res}
            return res
    except Exception as e:
        logger.warning(f"Live internship fetch failed: {e}")

    # 2. Database query fallback
    content = _query_latest_content("internships")
    if content and content.structured_data and "internships" in content.structured_data:
        internships = [InternshipItem(**i) for i in content.structured_data["internships"]]
        res = InternshipResponse(internships=internships)
        _INTERNSHIP_CACHE = {"timestamp": now, "data": res}
        return res

    return InternshipResponse(internships=[
        InternshipItem(role="Frontend Dev Intern", company="Swiggy", stipend="₹35,000/mo", duration="6 Months"),
        InternshipItem(role="AI / ML Research Intern", company="Ola Electric", stipend="₹40,000/mo", duration="4 Months"),
        InternshipItem(role="Product Design Intern", company="Cred", stipend="₹30,000/mo", duration="3 Months"),
    ])



def get_morning_wishes() -> MorningWishResponse:
    import datetime
    now = datetime.datetime.now()
    hour = now.hour
    day_of_year = now.timetuple().tm_yday

    if 5 <= hour < 12:
        greeting = "Good Morning! ☀️"
        messages = [
            "Start your day with clarity, focus, and purposeful drive. Make today count!",
            "Rise and conquer! Every morning offers a fresh start to make bold progress.",
            "Bring your best energy to today's goals. Small wins create giant leaps.",
        ]
    elif 12 <= hour < 17:
        greeting = "Good Afternoon! 🌤️"
        messages = [
            "Keep up the momentum and power through your midday milestones.",
            "Take a short breath, recharge your focus, and stay in flow.",
            "Midday progress check: stay dedicated to what truly matters today.",
        ]
    elif 17 <= hour < 21:
        greeting = "Good Evening! 🌇"
        messages = [
            "Unwind, reflect on today's accomplishments, and enjoy a peaceful evening.",
            "Take time to relax, recharge your mind, and celebrate your effort today.",
            "Acknowledge the steps you took forward today. Have a restful evening.",
        ]
    else:
        greeting = "Good Night & Rest Well! 🌙"
        messages = [
            "Rest deeply, let go of the day's stress, and wake up energized tomorrow.",
            "Recharge your mind and body tonight. Tomorrow brings fresh possibilities.",
            "Close today with gratitude. Peaceful dreams and sound sleep ahead.",
        ]

    msg = messages[day_of_year % len(messages)]
    return MorningWishResponse(greeting=greeting, message=msg)


def get_daily_upsc_notes() -> UpscDailyResponse:
    import datetime
    now = datetime.datetime.now()
    day_of_year = now.timetuple().tm_yday

    content = _query_latest_content("upsc")
    if content and content.title:
        sd = content.structured_data or {}
        paper = sd.get("gs_paper", "GS Paper II & III: Governance & Economy")
        summary = content.summary or content.raw_content or ""
        sentences = [s.strip() for s in summary.split(".") if len(s.strip()) > 15][:3]
        if not sentences:
            sentences = [content.title]
        return UpscDailyResponse(
            title=content.title,
            paper=paper,
            key_points=sentences,
            prelims_pointer=f"High relevance for Prelims Current Affairs & {paper} questions.",
            mains_angle=f"Critical analysis of policy implications related to {content.title[:60]}.",
            source=content.source_name or "PIB / Government of India",
            url=content.original_url or "https://pib.gov.in",
        )

    upsc_curated = [
        UpscDailyResponse(
            title="Electoral Reforms & Transparency in Campaign Financing",
            paper="GS Paper II: Polity & Governance",
            key_points=[
                "Supreme Court struck down Electoral Bonds Scheme as unconstitutional, violating Article 19(1)(a) (Right to Information).",
                "Section 29C of RPA 1951 and Companies Act Section 182 amendments were nullified.",
                "Applied the Proportionality Test: voter's fundamental right to know outweighs donor privacy in representative democracy.",
            ],
            prelims_pointer="Articles 19(1)(a), 324 (ECI plenary powers); Section 29C of Representation of the People Act 1951.",
            mains_angle="Examine the balance between curbing unaccounted cash in politics and ensuring donor transparency.",
            source="PIB & Supreme Court of India",
            url="https://pib.gov.in",
        ),
        UpscDailyResponse(
            title="National Green Hydrogen Mission & Energy Transition 2030",
            paper="GS Paper III: Economy & Environment",
            key_points=[
                "Targeting 5 MMT annual green hydrogen capacity and 125 GW renewable addition by 2030 with ₹19,744 Cr outlay.",
                "SIGHT (Strategic Interventions for Green Hydrogen Transition) program provides incentives for domestic electrolyser manufacturing.",
                "Aims to avert 50 MMT CO2 emissions per year and curb reliance on imported fossil fuels.",
            ],
            prelims_pointer="Nodal Ministry: Ministry of New and Renewable Energy (MNRE); SIGHT scheme components.",
            mains_angle="Critically analyze India's competitiveness to emerge as a global green hydrogen export hub by 2030.",
            source="Ministry of New and Renewable Energy / PIB",
            url="https://pib.gov.in",
        ),
        UpscDailyResponse(
            title="Inter-State River Water Disputes & Article 262 Framework",
            paper="GS Paper II: Federal Relations & Governance",
            key_points=[
                "Article 262 empowers Parliament to legislate on adjudication of disputes regarding inter-state rivers and valleys.",
                "Inter-State River Water Disputes Act 1956 bars Supreme Court jurisdiction over tribunal awards once constituted.",
                "Pending amendments propose a single standing tribunal with dispute resolution committees (DRC) for mediation.",
            ],
            prelims_pointer="Seventh Schedule: Entry 17 (State List) vs Entry 56 (Union List); Article 262 constitutional bar.",
            mains_angle="Discuss the systemic challenges in cooperative federalism hindering swift river dispute resolutions.",
            source="Sansad TV / PIB",
            url="https://pib.gov.in",
        ),
        UpscDailyResponse(
            title="Semiconductor India Mission & Digital Sovereignty",
            paper="GS Paper III: Science & Technology & Industrial Policy",
            key_points=[
                "₹76,000 crore fiscal package under India Semiconductor Mission (ISM) to build domestic silicon fabs and OSAT facilities.",
                "50% fiscal support provided on pari-passu basis across silicon wafer fabrication, display fabs, and compound semiconductors.",
                "Design Linked Incentive (DLI) scheme supports Indian startups with financial subsidies and EDA tool access.",
            ],
            prelims_pointer="ISM functions under Digital India Corporation (MeitY); DLI financial reimbursement thresholds.",
            mains_angle="How does semiconductor manufacturing independence protect India from global supply chain shocks?",
            source="MeitY / PIB",
            url="https://pib.gov.in",
        ),
        UpscDailyResponse(
            title="Uniform Civil Code (Article 44) & Constitutional Pluralism",
            paper="GS Paper II: Constitution & Fundamental Rights",
            key_points=[
                "Part IV (DPSP), Article 44 directs state to secure a uniform civil code across India; non-justiciable under Article 37.",
                "Key judicial benchmarks: Shah Bano (1985), Sarla Mudgal (1995), Shayara Bano (2017) emphasized gender equality.",
                "Constitutional interplay between Article 25 (freedom of religion), Article 14 (equality), and Article 21 (dignity).",
            ],
            prelims_pointer="Article 44 DPSP; Goa Civil Code (Portuguese Civil Code 1867) as historic precedent.",
            mains_angle="Evaluate how personal law reform can reconcile gender justice with the rights of religious minorities.",
            source="Law Commission of India / PIB",
            url="https://pib.gov.in",
        ),
    ]
    return upsc_curated[day_of_year % len(upsc_curated)]



def get_vc_deals() -> VCRoundResponse:
    content = _query_latest_content("fundingRounds", source_name="TechCrunch Startups")
    if content and content.structured_data:
        sd = content.structured_data
        deals = [VCRoundItem(
            company=sd.get("company", "Zepto"),
            round=sd.get("round", "Pre-IPO"),
            amount=sd.get("amount", "$340M"),
            investor=sd.get("investor", "StepStone"),
            valuation=sd.get("valuation", "$5B")
        )]
        return VCRoundResponse(deals=deals)
    return VCRoundResponse(deals=[
        VCRoundItem(company="Zepto", round="Series F", amount="$340M", investor="StepStone", valuation="$5B")
    ])


KNOWN_MOVIES = {
    "interstellar": {"platform": "Netflix / Prime", "rating": "8.7", "genre": "Sci-Fi / Drama", "poster_url": "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg"},
    "the office": {"platform": "Amazon Prime Video", "rating": "9.0", "genre": "Comedy / Sitcom", "poster_url": "https://image.tmdb.org/t/p/w500/7DJKHzAi83BmQrWLrYY5qDY4JJm.jpg"},
    "dark": {"platform": "Netflix", "rating": "8.7", "genre": "Sci-Fi / Mystery", "poster_url": "https://image.tmdb.org/t/p/w500/apbrbWs8M9lyOpJYU5WXrpFbk1Z.jpg"},
    "dune: part two": {"platform": "JioCinema / Prime", "rating": "8.5", "genre": "Sci-Fi / Adventure", "poster_url": "https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg"},
    "dune": {"platform": "JioCinema / Prime", "rating": "8.5", "genre": "Sci-Fi / Adventure", "poster_url": "https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg"},
    "panchayat season 3": {"platform": "Amazon Prime Video", "rating": "8.9", "genre": "Comedy / Drama", "poster_url": "https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg"},
    "panchayat": {"platform": "Amazon Prime Video", "rating": "8.9", "genre": "Comedy / Drama", "poster_url": "https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg"},
    "deadpool & wolverine": {"platform": "Disney+ Hotstar", "rating": "7.9", "genre": "Action / Comedy", "poster_url": "https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg"},
}


def get_movie_recs() -> MovieRecResponse:
    content = _query_latest_content("movieRecommendations")
    if content and content.structured_data and "recommendations" in content.structured_data:
        recs = []
        for r in content.structured_data["recommendations"]:
            item_data = dict(r)
            title_key = item_data.get("title", "").strip().lower()
            meta = KNOWN_MOVIES.get(title_key, {})
            if not item_data.get("rating") and meta.get("rating"):
                item_data["rating"] = meta["rating"]
            if (not item_data.get("platform") or item_data.get("platform") == "OTT"):
                if meta.get("platform"):
                    item_data["platform"] = meta["platform"]
                else:
                    reason = item_data.get("reason", "").lower()
                    if "netflix" in reason: item_data["platform"] = "Netflix"
                    elif "prime" in reason: item_data["platform"] = "Amazon Prime Video"
                    elif "hotstar" in reason or "disney" in reason: item_data["platform"] = "Disney+ Hotstar"
                    elif "jiocinema" in reason: item_data["platform"] = "JioCinema"
                    else: item_data["platform"] = "OTT Streaming"
            if not item_data.get("genre"):
                item_data["genre"] = meta.get("genre", "Drama / Entertainment")
            if not item_data.get("poster_url") and meta.get("poster_url"):
                item_data["poster_url"] = meta["poster_url"]
            recs.append(MovieRecItem(**item_data))
        if recs:
            return MovieRecResponse(recommendations=recs)

    return MovieRecResponse(recommendations=[
        MovieRecItem(
            title="Dune: Part Two",
            reason="🔥 Trending #1 Sci-Fi Epic",
            platform="JioCinema / Prime",
            genre="Sci-Fi / Adventure",
            rating="8.5",
            poster_url="https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg",
            source="JustWatch",
            url="https://www.justwatch.com/in/movie/dune-part-two",
        ),
        MovieRecItem(
            title="Panchayat Season 3",
            reason="✨ Top Rated Indian Comedy Drama",
            platform="Amazon Prime Video",
            genre="Comedy / Drama",
            rating="8.9",
            poster_url="https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg",
            source="JustWatch",
            url="https://www.justwatch.com/in/tv-show/panchayat",
        ),
        MovieRecItem(
            title="Deadpool & Wolverine",
            reason="⚡ Record-Breaking Action Hit",
            platform="Disney+ Hotstar",
            genre="Action / Comedy",
            rating="7.9",
            poster_url="https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg",
            source="JustWatch",
            url="https://www.justwatch.com/in/movie/deadpool-3",
        ),
        MovieRecItem(
            title="Interstellar",
            reason="🌌 Mind-bending Masterpiece",
            platform="Netflix / Prime",
            genre="Sci-Fi / Drama",
            rating="8.7",
            poster_url="https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
            source="JustWatch",
            url="https://www.justwatch.com/in/movie/interstellar",
        ),
    ])


def get_all_widgets_content(lat: float = None, lon: float = None, city: str = None) -> AllWidgetsContentResponse:
    def _safe(fn, fallback):
        try:
            return fn()
        except Exception as e:
            logger.warning(f"Error executing widget getter: {e}")
            return fallback

    return AllWidgetsContentResponse(
        weather=_safe(lambda: get_live_weather_aqi(lat=lat, lon=lon, city=city if city else "New Delhi"), WeatherAqiResponse(
            temperature="28°C", condition="Sunny & Clear", high_low="H: 32° L: 22°",
            city=city if city else "New Delhi", aqi=95, aqi_status="Moderate", pollutant="PM2.5 primary"
        )),
        markets=_safe(get_live_market_tickers, MarketTickersResponse(tickers=[
            MarketTickerItem(symbol="NIFTY 50", value="24,850.30", change_pct="+0.65%", is_positive=True),
            MarketTickerItem(symbol="SENSEX", value="81,520.10", change_pct="+0.52%", is_positive=True),
            MarketTickerItem(symbol="BANK NIFTY", value="51,240.80", change_pct="-0.18%", is_positive=False),
        ])),
        startups=_safe(get_startup_funding_deals, StartupDealsResponse(deals=[
            StartupDealItem(company="Zepto", round="Series F", amount="$340M", investor="StepStone Group"),
            StartupDealItem(company="Krutrim AI", round="Series A", amount="$50M", investor="Matrix Partners"),
        ])),
        upsc_quiz=_safe(get_daily_upsc_quiz, UpscQuizResponse(
            question="Which Indian state recently launched the 'Green Energy Corridor II' project for renewable energy integration?",
            options=[
                QuizOptionItem(label="A) Gujarat", is_correct=False),
                QuizOptionItem(label="B) Tamil Nadu", is_correct=False),
                QuizOptionItem(label="C) Rajasthan", is_correct=True),
                QuizOptionItem(label="D) Maharashtra", is_correct=False),
            ],
            explanation="Rajasthan initiated the Green Energy Corridor Phase II project for grid integration of 20GW renewable power."
        )),
        govt_exams=_safe(get_govt_exams, GovtExamsResponse(exams=[
            GovtExamItem(title="UPSC CSE Prelims 2026", status="Notification Active", date="24 May 2026"),
            GovtExamItem(title="SSC CGL Tier-1", status="Admit Card Available", date="18 Sep 2026"),
            GovtExamItem(title="IBPS PO Prelims", status="Application Live", date="12 Oct 2026"),
        ])),
        crypto=_safe(get_crypto_prices, CryptoResponse(cryptos=[
            CryptoItem(name="Bitcoin", symbol="BTC", price="$64,250", change="+2.4%", is_positive=True),
            CryptoItem(name="Ethereum", symbol="ETH", price="$2,780", change="+1.8%", is_positive=True),
            CryptoItem(name="Solana", symbol="SOL", price="$152", change="+4.1%", is_positive=True),
        ])),
        bullion=_safe(get_bullion_rates, BullionResponse(rates=[
            BullionItem(city="New Delhi", gold_24k="₹73,450/10g", silver="₹84,200/kg"),
            BullionItem(city="Mumbai", gold_24k="₹73,300/10g", silver="₹84,100/kg"),
            BullionItem(city="Bengaluru", gold_24k="₹73,400/10g", silver="₹84,350/kg"),
        ])),
        watchlist=_safe(get_watchlist, WatchlistResponse(stocks=[
            WatchlistItem(symbol="RELIANCE", price="₹2,980.50", change="+1.2%", is_positive=True),
            WatchlistItem(symbol="TCS", price="₹4,210.00", change="+0.8%", is_positive=True),
            WatchlistItem(symbol="HDFCBANK", price="₹1,640.20", change="-0.4%", is_positive=False),
        ])),
        space_tech=_safe(get_space_tech, SpaceTechResponse(
            agency="ISRO / NASA", mission="NISAR Earth Radar", date="2025-2026",
            description="Advanced dual-frequency radar satellite measuring subtle changes in Earth's surface and ice sheets.",
            source="ISRO"
        )),
        science_facts=_safe(get_science_facts, ScienceFactResponse(
            field="Astrophysics", fact="The James Webb Telescope detected complex carbon-bearing molecules in an infant star system 1,000 light-years away.",
            source="ScienceDaily"
        )),
        did_you_know=_safe(get_did_you_know, DidYouKnowResponse(
            trivia="Honey never spoils. Archaeologists have discovered 3,000-year-old honey in ancient Egyptian tombs that is still completely edible!",
            source="Wikipedia"
        )),
        internships=_safe(get_internships, InternshipResponse(internships=[
            InternshipItem(role="Frontend Dev Intern", company="Swiggy", stipend="₹35,000/mo", duration="6 Months"),
            InternshipItem(role="AI / ML Research Intern", company="Ola Electric", stipend="₹40,000/mo", duration="4 Months"),
            InternshipItem(role="Product Design Intern", company="Cred", stipend="₹30,000/mo", duration="3 Months"),
        ])),
        wishes=_safe(get_morning_wishes, MorningWishResponse(greeting="Good Morning!", message="Let's crush today's goals and make it count. You've got this!")),
        vc_deals=_safe(get_vc_deals, VCRoundResponse(deals=[
            VCRoundItem(company="Zepto", round="Series F", amount="$340M", investor="StepStone", valuation="$5B"),
        ])),
        movie_recs=_safe(get_movie_recs, MovieRecResponse(recommendations=[
            MovieRecItem(
                title="Dune: Part Two", reason="🔥 Trending #1 Sci-Fi Epic", platform="JioCinema / Prime",
                genre="Sci-Fi / Adventure", rating="8.5", poster_url="https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg",
                source="JustWatch", url="https://www.justwatch.com/in/movie/dune-part-two"
            ),
        ])),
        quote=_safe(get_daily_quote, DailyQuoteResponse(quote="The secret of getting ahead is getting started.", author="Mark Twain")),
        sports=_safe(get_sports_scores, SportsScoreResponse(
            team1="🇮🇳 INDIA", score1="186/3 (19.4 ov)",
            team2="🇦🇺 Australia", score2="175/8 (20 ov)",
            status_text="IND WON BY 7 WKS", is_live=False
        )),
        jobs=_safe(get_job_hiring_alerts, JobAlertsResponse(jobs=[
            JobAlertItem(role="Senior Flutter Developer", company="Razorpay", location="Bengaluru (Hybrid)", salary="₹24 - 36 LPA"),
            JobAlertItem(role="Backend Engineer (Python/FastAPI)", company="Groww", location="Bengaluru (On-site)", salary="₹22 - 32 LPA"),
        ])),
        learn_today=_safe(get_learn_today, LearnTodayResponse(
            title="Did you know?",
            fact="Octopuses have three hearts, and two of them stop beating when they swim.",
            source="ScienceDaily"
        )),
        movies_ott=_safe(get_movies_ott, MoviesOttResponse(movies=[
            MovieOttItem(
                title="Dune: Part Two", platform="JioCinema / Prime Video", genre="Sci-Fi / Adventure",
                release_date="Recently Released", release_type="New OTT Release", language="English / Hindi",
                synopsis="Paul Atreides unites with Chani and the Fremen to seek revenge against conspirators.",
                imdb_rating="8.5/10", source="JustWatch", url="https://www.justwatch.com/in/movie/dune-part-two"
            )
        ])),
        current_affairs=_safe(get_current_affairs, CurrentAffairsResponse(articles=[
            CurrentAffairsItem(headline="India advances renewable green energy corridor infrastructure phase II", source="The Hindu"),
            CurrentAffairsItem(headline="RBI holds repo rate steady; projects GDP growth at 7.2%", source="Economic Times"),
        ])),
        founder_stories=_safe(get_founder_stories, FounderStoryResponse(
            founder="Bhavish Aggarwal", company="Ola / Krutrim AI",
            story="Building India's first AI unicorn from the ground up, scaling indigenous computing and EV infrastructure.",
            source="YourStory"
        )),
        daily_motivation=_safe(get_daily_motivation, DailyQuoteResponse(quote="Your only limitation is the one you set up in your own mind.", author="Daily Motivation")),
        upsc_daily=_safe(get_daily_upsc_notes, None),
        daily_quiz=_safe(get_daily_5_quiz, None),
    )
