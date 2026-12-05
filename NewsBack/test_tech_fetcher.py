"""
test_tech_fetcher.py
--------------------
Unit tests for the enhanced technology news fetching and source diversity logic.
"""

import unittest
from config import (
    get_max_articles_for_category,
    get_min_articles_for_category,
    get_max_articles_per_source_for_category,
    MIN_TECH_ARTICLES_PER_FETCH,
    MAX_TECH_ARTICLES_PER_FETCH,
    MAX_ARTICLES_PER_SOURCE_FOR_TECH,
    MAX_ARTICLES_PER_CATEGORY,
    SOURCE_TIER_1,
)
from fetchers import clean_source_name, _matches_category, DEDICATED_TECH_SOURCES


class TestTechFetcher(unittest.TestCase):
    def test_tech_category_limits(self):
        # Technology limits
        self.assertEqual(get_min_articles_for_category("Technology"), 10)
        self.assertEqual(get_max_articles_for_category("Technology"), 15)
        self.assertEqual(get_max_articles_per_source_for_category("Technology"), 2)

        # Standard category limits
        self.assertEqual(get_min_articles_for_category("Business"), 1)
        self.assertEqual(get_max_articles_for_category("Business"), 3)
        self.assertEqual(get_max_articles_per_source_for_category("Business"), 3)

    def test_clean_source_name_tech(self):
        samples = [
            ("TLDR RSS Feed", "https://tldr.tech/api/rss/tech", "TLDR Tech"),
            ("TLDR AI", "https://tldr.tech/api/rss/ai", "TLDR AI"),
            ("TechCrunch", "https://techcrunch.com/feed/", "TechCrunch"),
            ("The Verge", "https://www.theverge.com/rss/index.xml", "The Verge"),
            ("Ars Technica", "https://feeds.arstechnica.com/arstechnica/index", "Ars Technica"),
            ("Wired", "https://www.wired.com/feed/rss", "Wired"),
            ("Engadget", "https://www.engadget.com/rss.xml", "Engadget"),
            ("MIT Technology Review", "https://www.technologyreview.com/feed/", "MIT Tech Review"),
            ("BleepingComputer", "https://www.bleepingcomputer.com/feed/", "BleepingComputer"),
            ("Slashdot", "http://rss.slashdot.org/Slashdot/slashdotMain", "Slashdot"),
            ("The Hindu: Technology News Today", "https://www.thehindu.com/sci-tech/technology/feeder/default.rss", "The Hindu"),
        ]

        for raw, url, expected in samples:
            with self.subTest(raw=raw, url=url):
                cleaned = clean_source_name(raw, feed_url=url)
                self.assertEqual(cleaned, expected)

    def test_matches_category_dedicated_tech(self):
        # Even with generic title/snippet, dedicated tech source must match Technology
        title = "Weekly Roundup and Updates"
        snippet = "Here are the top stories this week."

        self.assertTrue(
            _matches_category(f"{title} {snippet}", "Technology", source_or_url="https://techcrunch.com/feed/ TechCrunch")
        )
        self.assertTrue(
            _matches_category(f"{title} {snippet}", "Technology", source_or_url="https://tldr.tech/api/rss/tech TLDR Tech")
        )

        # Dedicated tech source should not match unrelated category like Law without keywords
        self.assertFalse(
            _matches_category(f"{title} {snippet}", "Law", source_or_url="https://techcrunch.com/feed/ TechCrunch")
        )

    def test_tech_sources_in_tier_1(self):
        self.assertIn("tldr", SOURCE_TIER_1)
        self.assertIn("techcrunch", SOURCE_TIER_1)
        self.assertIn("the verge", SOURCE_TIER_1)
        self.assertIn("ars technica", SOURCE_TIER_1)
        self.assertIn("wired", SOURCE_TIER_1)


if __name__ == "__main__":
    unittest.main()
