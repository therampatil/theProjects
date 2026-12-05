"""
test_freshness.py
-----------------
Unit tests for the news freshness improvements:
1. RSS entry age filtering (_entry_too_old)
2. RSS entry date sorting (_sort_entries_by_date)
3. Recency scoring in ranker (_recency_score, score_article)
4. Freshness constants in config
"""

import time
import calendar
from datetime import datetime, timezone, timedelta
import unittest

from config import (
    MAX_ARTICLE_AGE_HOURS,
    SCORE_WEIGHT_RECENCY,
    SCORE_WEIGHT_SNIPPET_LENGTH,
    SCORE_WEIGHT_KEYWORD_DENSITY,
    SCORE_WEIGHT_SOURCE_TIER,
)
from fetchers import _entry_too_old, _sort_entries_by_date
from ranker import _recency_score, score_article


class TestFreshnessConfig(unittest.TestCase):
    def test_config_constants(self):
        self.assertEqual(MAX_ARTICLE_AGE_HOURS, 3)
        self.assertAlmostEqual(SCORE_WEIGHT_RECENCY, 0.35)
        # Weights should sum to 1.0 (or close to 1.0)
        total_weight = (
            SCORE_WEIGHT_RECENCY
            + SCORE_WEIGHT_SNIPPET_LENGTH
            + SCORE_WEIGHT_KEYWORD_DENSITY
            + SCORE_WEIGHT_SOURCE_TIER
        )
        self.assertAlmostEqual(total_weight, 1.0)


class TestFetcherFreshness(unittest.TestCase):
    def test_entry_too_old_fresh(self):
        # Entry 1 hour old
        t_struct = time.gmtime(time.time() - 1 * 3600)
        entry = {"published_parsed": t_struct}
        self.assertFalse(_entry_too_old(entry, max_age_hours=3))

    def test_entry_too_old_stale(self):
        # Entry 5 hours old
        t_struct = time.gmtime(time.time() - 5 * 3600)
        entry = {"published_parsed": t_struct}
        self.assertTrue(_entry_too_old(entry, max_age_hours=3))

    def test_entry_too_old_updated_parsed_fallback(self):
        # Entry 5 hours old via updated_parsed
        t_struct = time.gmtime(time.time() - 5 * 3600)
        entry = {"updated_parsed": t_struct}
        self.assertTrue(_entry_too_old(entry, max_age_hours=3))

        # Entry 0.5 hour old via updated_parsed
        t_struct_recent = time.gmtime(time.time() - 1800)
        entry_recent = {"updated_parsed": t_struct_recent}
        self.assertFalse(_entry_too_old(entry_recent, max_age_hours=3))

    def test_entry_too_old_undated(self):
        # Undated entry is not discarded
        entry = {}
        self.assertFalse(_entry_too_old(entry, max_age_hours=3))

    def test_entry_too_old_disabled(self):
        # When max_age_hours is 0, nothing is filtered
        t_struct = time.gmtime(time.time() - 100 * 3600)
        entry = {"published_parsed": t_struct}
        self.assertFalse(_entry_too_old(entry, max_age_hours=0))

    def test_sort_entries_by_date(self):
        now = time.time()
        e_recent = {"title": "Recent", "published_parsed": time.gmtime(now - 3600)}
        e_mid = {"title": "Mid", "published_parsed": time.gmtime(now - 7200)}
        e_old = {"title": "Old", "published_parsed": time.gmtime(now - 36000)}
        e_undated = {"title": "Undated"}

        raw_list = [e_mid, e_old, e_undated, e_recent]
        sorted_list = _sort_entries_by_date(raw_list)

        self.assertEqual(sorted_list[0]["title"], "Recent")
        self.assertEqual(sorted_list[1]["title"], "Mid")
        self.assertEqual(sorted_list[2]["title"], "Old")
        self.assertEqual(sorted_list[3]["title"], "Undated")


class TestRankerRecency(unittest.TestCase):
    def test_recency_score_recent(self):
        # 0.5 hour ago -> 1.0
        ts = (datetime.now(timezone.utc) - timedelta(minutes=30)).isoformat()
        article = {"published_at": ts}
        self.assertEqual(_recency_score(article), 1.0)

    def test_recency_score_decay(self):
        # 2 hours ago -> exactly halfway between 1h and 3h: 1.0 - (2 - 1)/2 = 0.5
        ts = (datetime.now(timezone.utc) - timedelta(hours=2)).isoformat()
        article = {"published_at": ts}
        self.assertAlmostEqual(_recency_score(article), 0.5, places=2)

    def test_recency_score_stale(self):
        # 4 hours ago -> 0.0
        ts = (datetime.now(timezone.utc) - timedelta(hours=4)).isoformat()
        article = {"published_at": ts}
        self.assertEqual(_recency_score(article), 0.0)

    def test_recency_score_undated_or_malformed(self):
        self.assertEqual(_recency_score({}), 0.0)
        self.assertEqual(_recency_score({"published_at": ""}), 0.0)
        self.assertEqual(_recency_score({"published_at": "not-a-date"}), 0.0)

    def test_score_article_fresh_vs_stale(self):
        # Compare identical articles except for publication time
        now_ts = datetime.now(timezone.utc).isoformat()
        old_ts = (datetime.now(timezone.utc) - timedelta(hours=20)).isoformat()

        fresh_article = {
            "title": "Major breakthrough in tech",
            "snippet": "This is a detailed snippet about technology innovations." * 5,
            "category": "Technology",
            "source": "The Verge",
            "published_at": now_ts,
        }

        stale_article = {
            "title": "Major breakthrough in tech",
            "snippet": "This is a detailed snippet about technology innovations." * 5,
            "category": "Technology",
            "source": "The Verge",
            "published_at": old_ts,
        }

        score_fresh = score_article(fresh_article)
        score_stale = score_article(stale_article)

        # Difference should be exactly SCORE_WEIGHT_RECENCY * (1.0 - 0.0) = 0.35
        self.assertGreater(score_fresh, score_stale)
        self.assertAlmostEqual(score_fresh - score_stale, SCORE_WEIGHT_RECENCY, places=2)


if __name__ == "__main__":
    unittest.main()
