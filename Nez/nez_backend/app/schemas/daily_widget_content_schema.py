from typing import List, Optional
from pydantic import BaseModel, Field


class WeatherAqiResponse(BaseModel):
    temperature: str = Field("28°C", description="Current temperature string")
    condition: str = Field("Sunny & Clear", description="Weather condition description")
    high_low: str = Field("H: 32° L: 22°", description="High and low temperature string")
    city: str = Field("New Delhi", description="City name")
    aqi: int = Field(115, description="Air Quality Index value")
    aqi_status: str = Field("Moderate", description="AQI severity label")
    pollutant: str = Field("PM2.5 primary pollutant", description="Primary air pollutant")


class MarketTickerItem(BaseModel):
    symbol: str = Field(..., description="Ticker name, e.g. NIFTY 50")
    value: str = Field(..., description="Current value string")
    change_pct: str = Field(..., description="Percentage change")
    is_positive: bool = Field(True, description="Whether change is positive")


class MarketTickersResponse(BaseModel):
    tickers: List[MarketTickerItem]


class StartupDealItem(BaseModel):
    company: str = Field(..., description="Startup company name")
    round: str = Field(..., description="Funding round, e.g. Series A")
    amount: str = Field(..., description="Funding amount raised")
    investor: str = Field(..., description="Lead investor name")
    source: Optional[str] = "Inc42"
    url: Optional[str] = None


class StartupDealsResponse(BaseModel):
    deals: List[StartupDealItem]


class QuizOptionItem(BaseModel):
    label: str
    is_correct: bool = False




class CryptoItem(BaseModel):
    symbol: str
    name: str
    price: str
    change: str
    is_positive: bool

class CryptoResponse(BaseModel):
    cryptos: List[CryptoItem]

class BullionItem(BaseModel):
    city: str
    gold_24k: str
    silver: str

class BullionResponse(BaseModel):
    rates: List[BullionItem]

class WatchlistItem(BaseModel):
    symbol: str
    price: str
    change: str
    is_positive: bool

class WatchlistResponse(BaseModel):
    stocks: List[WatchlistItem]

class SpaceTechResponse(BaseModel):
    agency: str
    mission: str
    date: str
    description: str
    source: Optional[str] = "NASA / ISRO"
    url: Optional[str] = None

class ScienceFactResponse(BaseModel):
    field: str
    fact: str
    source: Optional[str] = "ScienceDaily"
    url: Optional[str] = None

class DidYouKnowResponse(BaseModel):
    trivia: str
    source: Optional[str] = "Wikipedia"
    url: Optional[str] = None

class FootballScoreResponse(BaseModel):
    league: str
    team1: str
    score1: int
    team2: str
    score2: int
    status: str
    minute: str
    source: Optional[str] = "Football-Data.org"
    url: Optional[str] = None

class InternshipItem(BaseModel):
    role: str
    company: str
    stipend: str
    duration: str
    source: Optional[str] = "Internshala"
    url: Optional[str] = None

class InternshipResponse(BaseModel):
    internships: List[InternshipItem]

class MorningWishResponse(BaseModel):
    greeting: str
    message: str

class VCRoundItem(BaseModel):
    company: str
    round: str
    amount: str
    investor: str
    valuation: Optional[str] = None
    source: Optional[str] = "TechCrunch"
    url: Optional[str] = None

class VCRoundResponse(BaseModel):
    deals: List[VCRoundItem]

class MovieRecItem(BaseModel):
    title: str
    reason: str
    platform: Optional[str] = "OTT"
    genre: Optional[str] = "Cinema"
    rating: Optional[str] = None
    poster_url: Optional[str] = None
    source: Optional[str] = "JustWatch"
    url: Optional[str] = None

class MovieRecResponse(BaseModel):
    recommendations: List[MovieRecItem]

class UpscQuizResponse(BaseModel):
    question: str
    options: List[QuizOptionItem]
    explanation: Optional[str] = None
    source: Optional[str] = "Nez AI / PIB"
    url: Optional[str] = None

class QuizQuestionItem(BaseModel):
    category: Optional[str] = "GENERAL KNOWLEDGE"
    question: str
    options: List[QuizOptionItem]
    explanation: Optional[str] = None

class DailyQuizResponse(BaseModel):
    questions: List[QuizQuestionItem]


class UpscDailyResponse(BaseModel):
    title: str
    paper: str  # e.g. "GS Paper II: Polity & Governance"
    key_points: List[str]
    prelims_pointer: Optional[str] = None
    mains_angle: Optional[str] = None
    source: Optional[str] = "PIB / Sansad TV"
    url: Optional[str] = None


class GovtExamItem(BaseModel):
    title: str
    status: str  # e.g., "Admit Card Out", "Notification"
    date: str    # e.g., "12 Aug 2026"
    source: Optional[str] = "Employment News"
    url: Optional[str] = None

class GovtExamsResponse(BaseModel):
    exams: List[GovtExamItem]


class DailyQuoteResponse(BaseModel):
    quote: str
    author: str


class SportsScoreResponse(BaseModel):
    team1: str
    score1: str
    team2: str
    score2: str
    status_text: str
    is_live: bool = False
    source: Optional[str] = "Cricbuzz"
    url: Optional[str] = None


class JobAlertItem(BaseModel):
    role: str
    company: str
    location: str
    salary: str
    source: Optional[str] = "LinkedIn Jobs"
    url: Optional[str] = None


class JobAlertsResponse(BaseModel):
    jobs: List[JobAlertItem]



class LearnTodayResponse(BaseModel):
    title: str
    fact: str
    source: str
    url: Optional[str] = None


class MovieOttItem(BaseModel):
    title: str
    platform: str
    genre: str
    release_date: Optional[str] = None
    release_type: Optional[str] = "New Release"
    language: Optional[str] = None
    poster_url: Optional[str] = None
    synopsis: Optional[str] = None
    imdb_rating: Optional[str] = None
    source: Optional[str] = "JustWatch"
    url: Optional[str] = None


class MoviesOttResponse(BaseModel):
    movies: List[MovieOttItem]


class CurrentAffairsItem(BaseModel):
    headline: str
    source: str
    url: Optional[str] = None


class CurrentAffairsResponse(BaseModel):
    articles: List[CurrentAffairsItem]


class FounderStoryResponse(BaseModel):
    founder: str
    company: str
    story: str
    source: Optional[str] = "YourStory"
    url: Optional[str] = None


class AllWidgetsContentResponse(BaseModel):
    weather: WeatherAqiResponse
    markets: MarketTickersResponse
    startups: StartupDealsResponse
    upsc_quiz: UpscQuizResponse
    quote: DailyQuoteResponse
    sports: SportsScoreResponse
    jobs: JobAlertsResponse
    learn_today: LearnTodayResponse
    movies_ott: MoviesOttResponse
    current_affairs: CurrentAffairsResponse
    founder_stories: FounderStoryResponse
    daily_motivation: DailyQuoteResponse
    govt_exams: Optional[GovtExamsResponse] = None
    crypto: Optional[CryptoResponse] = None
    bullion: Optional[BullionResponse] = None
    watchlist: Optional[WatchlistResponse] = None
    space_tech: Optional[SpaceTechResponse] = None
    science_facts: Optional[ScienceFactResponse] = None
    did_you_know: Optional[DidYouKnowResponse] = None
    football: Optional[FootballScoreResponse] = None
    internships: Optional[InternshipResponse] = None
    wishes: Optional[MorningWishResponse] = None
    vc_deals: Optional[VCRoundResponse] = None
    movie_recs: Optional[MovieRecResponse] = None
    upsc_daily: Optional[UpscDailyResponse] = None
    daily_quiz: Optional[DailyQuizResponse] = None
