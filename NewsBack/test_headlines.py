"""
test_headlines.py
-----------------
Developer utility script to test the headlines extraction logic in isolation
without running the full RSS fetching / scraper pipeline.
"""

import logging
import sys
from dotenv import load_dotenv

from database import get_supabase_client
from headlines_extractor import extract_and_save_headlines

# Configure Logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.StreamHandler(sys.stdout)]
)
logger = logging.getLogger(__name__)

def test_run():
    logger.info("Initializing environment...")
    load_dotenv()

    logger.info("Initializing Supabase client...")
    try:
        db_client = get_supabase_client()
    except Exception as exc:
        logger.error("Failed to initialize Supabase client: %s", exc)
        return

    logger.info("Triggering headlines extraction logic...")
    try:
        saved_count = extract_and_save_headlines(db_client)
        logger.info("SUCCESS: Curated and saved %d headlines!", saved_count)
    except Exception as exc:
        logger.error("Headlines extraction failed with an exception:", exc_info=True)

if __name__ == "__main__":
    test_run()
