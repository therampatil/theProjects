"""
test_maharashtra_headlines.py
------------------------------
Unit tests for Maharashtra headlines scoring and diversity selection logic.
"""

import unittest
from datetime import datetime, timezone, timedelta
from headlines_extractor import (
    score_maharashtra_headline_candidate,
    select_diverse_maharashtra_headlines,
    _maharashtra_source_tier_score,
)


class TestMaharashtraHeadlines(unittest.TestCase):
    def test_source_tier_scoring(self):
        tier1_article = {"source": "ABP Majha"}
        tier2_article = {"source": "Google News Marathi"}
        unknown_article = {"source": "Random Blog"}

        self.assertAlmostEqual(_maharashtra_source_tier_score(tier1_article), 1.0)
        self.assertAlmostEqual(_maharashtra_source_tier_score(tier2_article), 0.6)
        self.assertAlmostEqual(_maharashtra_source_tier_score(unknown_article), 0.2)

    def test_candidate_scoring(self):
        now_iso = datetime.now(timezone.utc).isoformat()
        article = {
            "title": "महाराष्ट्रात नवीन मेट्रो मार्गाचे उद्घाटन",
            "source": "Lokmat",
            "overview": "मुख्यमंत्री आणि उपमुख्यमंत्र्यांच्या हस्ते आज पुण्यातील नवीन मेट्रो मार्गाचे लोकार्पण करण्यात आले. यामुळे प्रवाशांचा वेळ वाचणार आहे.",
            "published_at": now_iso,
        }
        score = score_maharashtra_headline_candidate(article)
        # Recency is fresh (~1.0 * 0.4), Lokmat is Tier 1 (1.0 * 0.3), Richness > 0 (>0.1 * 0.3)
        self.assertGreater(score, 0.7)

    def test_diverse_headlines_selection(self):
        now = datetime.now(timezone.utc)
        articles = [
            # 4 articles from ABP Majha
            {
                "title": f"ABP Story {i}",
                "url": f"https://abp.com/{i}",
                "source": "ABP Majha",
                "overview": "दीर्घ सारांश " * 10,
                "published_at": (now - timedelta(hours=i)).isoformat(),
            }
            for i in range(4)
        ] + [
            # 3 articles from TV9 Marathi
            {
                "title": f"TV9 Story {i}",
                "url": f"https://tv9.com/{i}",
                "source": "TV9 Marathi",
                "overview": "दीर्घ सारांश " * 10,
                "published_at": (now - timedelta(hours=i)).isoformat(),
            }
            for i in range(3)
        ] + [
            # 3 articles from Saam TV
            {
                "title": f"Saam Story {i}",
                "url": f"https://saam.com/{i}",
                "source": "Saam TV",
                "overview": "दीर्घ सारांश " * 10,
                "published_at": (now - timedelta(hours=i)).isoformat(),
            }
            for i in range(3)
        ] + [
            # 2 articles from Lokmat
            {
                "title": f"Lokmat Story {i}",
                "url": f"https://lokmat.com/{i}",
                "source": "Lokmat",
                "overview": "दीर्घ सारांश " * 10,
                "published_at": (now - timedelta(hours=i)).isoformat(),
            }
            for i in range(2)
        ]

        selected = select_diverse_maharashtra_headlines(articles, count=8)
        self.assertEqual(len(selected), 8)

        # Check publisher distribution: ABP Majha should not monopolize
        sources = [a["source"] for a in selected]
        self.assertIn("ABP Majha", sources)
        self.assertIn("TV9 Marathi", sources)
        self.assertIn("Saam TV", sources)
        self.assertIn("Lokmat", sources)

        # Soft cap should prevent any single publisher from having > 2 in the first 8
        abp_count = sum(1 for s in sources if s == "ABP Majha")
        self.assertLessEqual(abp_count, 2)


if __name__ == "__main__":
    unittest.main()
