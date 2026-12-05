import logging
from app.core.database import SessionLocal
from app.ingestion.pipeline import IngestionPipeline

from app.ingestion.fetchers.weather_fetcher import WeatherFetcher
from app.ingestion.fetchers.ai_headlines_fetcher import AIHeadlinesFetcher
from app.ingestion.fetchers.upsc_fetcher import UpscFetcher
from app.ingestion.fetchers.govt_exams_fetcher import GovtExamsFetcher
from app.ingestion.fetchers.current_affairs_fetcher import CurrentAffairsFetcher
from app.ingestion.fetchers.science_fetcher import ScienceFetcher
from app.ingestion.fetchers.space_fetcher import SpaceFetcher
from app.ingestion.fetchers.startup_fetcher import StartupFetcher
from app.ingestion.fetchers.vc_fetcher import VCFetcher
from app.ingestion.fetchers.founder_stories_fetcher import FounderStoriesFetcher
from app.ingestion.fetchers.stock_fetcher import StockFetcher
from app.ingestion.fetchers.bullion_fetcher import BullionFetcher
from app.ingestion.fetchers.crypto_fetcher import CryptoFetcher
from app.ingestion.fetchers.cricket_fetcher import CricketFetcher

from app.ingestion.fetchers.movies_ott_fetcher import MoviesOttFetcher
from app.ingestion.fetchers.wikipedia_fetcher import WikipediaFetcher
from app.ingestion.fetchers.jobs_fetcher import JobsFetcher
from app.ingestion.fetchers.internships_fetcher import InternshipsFetcher
from app.ingestion.fetchers.quiz_generator import QuizGeneratorFetcher

logger = logging.getLogger(__name__)


def run_frequent_ingestion():
    """Runs frequently (every 10 minutes) for fast-changing data: Weather, Stocks, Bullion, Crypto, Cricket."""
    logger.info("Executing frequent ingestion jobs...")
    with SessionLocal() as db:
        pipeline = IngestionPipeline(db)
        pipeline.run_fetcher(WeatherFetcher())
        pipeline.run_fetcher(StockFetcher())
        pipeline.run_fetcher(BullionFetcher())
        pipeline.run_fetcher(CryptoFetcher())
        pipeline.run_fetcher(CricketFetcher())


def run_periodic_ingestion():
    """Runs periodically (every 30 minutes) for news feeds: TechCrunch, Reuters, PIB, Science, NASA, VC."""
    logger.info("Executing periodic ingestion jobs...")
    with SessionLocal() as db:
        pipeline = IngestionPipeline(db)
        pipeline.run_fetcher(AIHeadlinesFetcher())
        pipeline.run_fetcher(CurrentAffairsFetcher())
        pipeline.run_fetcher(UpscFetcher())
        pipeline.run_fetcher(ScienceFetcher())
        pipeline.run_fetcher(SpaceFetcher())
        pipeline.run_fetcher(VCFetcher())


def run_daily_ingestion():
    """Runs daily for slow-changing content: Startups, Founder Stories, Movies, Trivia, Govt Exams, Quiz."""
    logger.info("Executing daily ingestion jobs...")
    with SessionLocal() as db:
        pipeline = IngestionPipeline(db)
        pipeline.run_fetcher(StartupFetcher())
        pipeline.run_fetcher(FounderStoriesFetcher())
        pipeline.run_fetcher(MoviesOttFetcher())
        pipeline.run_fetcher(WikipediaFetcher())
        pipeline.run_fetcher(GovtExamsFetcher())
        pipeline.run_fetcher(JobsFetcher())
        pipeline.run_fetcher(InternshipsFetcher())
        pipeline.run_fetcher(QuizGeneratorFetcher(db))


def run_all_ingestion_now():
    """Trigger full ingestion across all registered fetchers immediately."""
    logger.info("Triggering FULL ingestion run across all sources...")
    run_frequent_ingestion()
    run_periodic_ingestion()
    run_daily_ingestion()
