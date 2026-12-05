"""
divide_extractor.py
-------------------
"The Divide" — Daily Debate Topic Extraction Module.

selects one polarising news topic per day from the processed articles database,
generates a structured debate card via the NVIDIA NIM LLM, and persists it to the
``the_divide`` Supabase table.

The topic is set **once per day**: if a record for today's date already exists,
the module exits immediately without overwriting it — users may already be voting.
"""

from __future__ import annotations

import json
import logging
import time
from datetime import date, datetime, timedelta, timezone
from typing import Any

from supabase import Client

from config import (
    AI_BASE_BACKOFF_SECONDS,
    AI_MAX_BACKOFF_SECONDS,
    AI_MAX_RETRIES,
    SOURCE_TIER_1,
    SOURCE_TIER_2,
)
from processor import initialize_llm, AI_MODEL_FALLBACK_CHAIN
from database import save_divide

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Self-contained Constants (to avoid config mismatch)
# ---------------------------------------------------------------------------

DIVIDE_TABLE = "the_divide"
DIVIDE_LOOKBACK_HOURS = 24
DIVIDE_CANDIDATE_POOL = 5
DIVIDE_CONTROVERSY_BONUS_WEIGHT = 0.5
DIVIDE_CONTROVERSY_KEYWORD_CAP = 5.0

DIVIDE_ELIGIBLE_CATEGORIES = [
    "Law",
    "Society",
    "Global",
    "Environment",
    "Technology",
    "Social",
    "Education",
]

# Standard news richness cap for scoring
HEADLINE_RICHNESS_CAP = 300.0

# Keywords that signal a story may be polarising / two-sided.
CONTROVERSY_KEYWORDS: list[str] = [
    "debate", "controversial", "split", "divided", "opposed", "against",
    "privacy", "rights", "protest", "ban", "censor", "mandate", "compulsory",
    "regulate", "regulation", "surveillance", "restrict", "freedom", "conflict",
    "disputed", "critics", "supporters", "backlash", "concern", "threat",
    "burden", "penalty", "opposition", "challenged", "reform", "repeal",
    "amendment", "crackdown", "lawsuit", "petition", "violation",
    "unconstitutional", "discrimination", "inequality", "polarising",
    "outrage", "objection", "controversy",
]

REQUIRED_DIVIDE_KEYS: frozenset[str] = frozenset({
    "chosen_index",
    "title",
    "description",
    "tags",
    "argument_for",
    "argument_against",
})


# ---------------------------------------------------------------------------
# Scoring helpers
# ---------------------------------------------------------------------------

def _recency_score(article: dict[str, Any]) -> float:
    """Linear freshness score in [0.2, 1.0] based on created_at."""
    raw_ts = article.get("created_at") or article.get("published_at") or ""
    if not raw_ts:
        return 0.2
    try:
        ts = datetime.fromisoformat(raw_ts.replace("Z", "+00:00"))
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=timezone.utc)
        age_hours = (datetime.now(timezone.utc) - ts).total_seconds() / 3600.0
    except (ValueError, TypeError):
        return 0.2

    if age_hours <= 3.0:
        return 1.0
    span = float(DIVIDE_LOOKBACK_HOURS) - 3.0
    elapsed = age_hours - 3.0
    fraction = min(elapsed / span, 1.0)
    return 1.0 - fraction * 0.8


def _source_tier_score(article: dict[str, Any]) -> float:
    """Return 1.0 / 0.6 / 0.2 based on source editorial quality tier."""
    source = (article.get("source", "") or "").lower()
    if any(t in source for t in SOURCE_TIER_1):
        return 1.0
    if any(t in source for t in SOURCE_TIER_2):
        return 0.6
    return 0.2


def _richness_score(text: str) -> float:
    """Normalised text length in [0.0, 1.0] capped at HEADLINE_RICHNESS_CAP."""
    return min(len(text or ""), HEADLINE_RICHNESS_CAP) / HEADLINE_RICHNESS_CAP


def _controversy_score(article: dict[str, Any]) -> float:
    """
    Return a controversy potential score in [0.0, 1.0] based on
    title, overview, and topic_of_news fields.
    """
    combined = " ".join([
        article.get("title", ""),
        article.get("overview", ""),
        article.get("topic_of_news", ""),
        article.get("category", ""),
    ]).lower()
    hits = sum(1 for kw in CONTROVERSY_KEYWORDS if kw in combined)
    return min(hits / DIVIDE_CONTROVERSY_KEYWORD_CAP, 1.0)


def score_divide_candidate(article: dict[str, Any]) -> float:
    """
    Composite importance + controversy score for a single candidate article.
    """
    s_recency     = _recency_score(article)
    s_source      = _source_tier_score(article)
    s_richness    = _richness_score(article.get("overview", ""))
    s_controversy = _controversy_score(article)

    # Weights: 30% recency, 30% source quality, 40% controversy
    score = (
        0.3 * s_recency
        + 0.3 * s_source
        + 0.4 * s_controversy
    )
    return score


# ---------------------------------------------------------------------------
# Database helpers
# ---------------------------------------------------------------------------

def _today_divide_exists(client: Client) -> bool:
    """Return True if a row for today's date already exists in the_divide."""
    today_str = date.today().isoformat()
    try:
        response = (
            client.table(DIVIDE_TABLE)
            .select("id")
            .eq("topic_date", today_str)
            .limit(1)
            .execute()
        )
        return bool(response.data)
    except Exception as exc:
        logger.warning(
            "[Divide] Could not check for existing today's topic. Error: %s", exc
        )
        return False


def fetch_divide_candidates(client: Client) -> list[dict[str, Any]]:
    """
    Fetch articles from the articles table from the last 24 hours,
    filtering to debate-eligible categories if possible, with automatic fallback
    to all articles if the pool is too small.
    """
    cutoff = (
        datetime.now(timezone.utc) - timedelta(hours=DIVIDE_LOOKBACK_HOURS)
    ).isoformat()

    try:
        # Fetch from eligible categories first
        response = (
            client.table("articles")
            .select("*")
            .gte("created_at", cutoff)
            .in_("category", DIVIDE_ELIGIBLE_CATEGORIES)
            .order("created_at", desc=True)
            .execute()
        )
        articles = response.data or []
        logger.info("[Divide] Fetched %d candidate articles from last 24h (eligible categories).", len(articles))
        
        # Fallback if too few eligible candidates
        if len(articles) < DIVIDE_CANDIDATE_POOL:
            logger.info("[Divide] Under 5 articles in eligible categories. Fetching general articles fallback...")
            fallback_resp = (
                client.table("articles")
                .select("*")
                .gte("created_at", cutoff)
                .order("created_at", desc=True)
                .execute()
            )
            articles = fallback_resp.data or []
            logger.info("[Divide] Fallback fetched %d candidate articles.", len(articles))

        return articles
    except Exception as exc:
        logger.error("[Divide] Failed to fetch candidate articles. Error: %s", exc)
        return []


def select_top_divide_candidates(articles: list[dict[str, Any]], n: int = DIVIDE_CANDIDATE_POOL) -> list[dict[str, Any]]:
    """Score candidates and return the top n debate-worthy articles."""
    if not articles:
        return []
    scored = sorted(articles, key=score_divide_candidate, reverse=True)
    return scored[:n]


# ---------------------------------------------------------------------------
# LLM generation
# ---------------------------------------------------------------------------

def _format_candidates_for_prompt(candidates: list[dict[str, Any]]) -> str:
    """Format the top candidates into a numbered block for the LLM prompt."""
    lines: list[str] = []
    for i, art in enumerate(candidates, start=1):
        lines.append(f"CANDIDATE {i}:")
        lines.append(f"  Title:    {art.get('title', 'N/A')}")
        lines.append(f"  Category: {art.get('category', 'N/A')}")
        lines.append(f"  Source:   {art.get('source', 'N/A')}")
        lines.append(f"  Overview: {art.get('overview', 'N/A')}")
        lines.append(f"  Topic:    {art.get('topic_of_news', 'N/A')}")
        lines.append("")
    return "\n".join(lines)


def generate_divide_with_llm(candidates: list[dict[str, Any]], model: Any) -> dict[str, Any] | None:
    """
    Ask the LLM to pick the most divisive candidate and generate the debate card.
    """
    if not candidates:
        logger.warning("[Divide] No candidates to send to LLM.")
        return None

    candidates_text = _format_candidates_for_prompt(candidates)

    prompt = f"""You are a senior editor designing "The Divide" — a daily debate card feature in a news app where users vote FOR or AGAINST a controversial policy or social issue.

Your task is to look at the {len(candidates)} news stories below and:
1. Identify the ONE story that represents a **genuine societal divide** — where reasonable, intelligent people hold STRONGLY opposing views.
   - Prefer stories about policy decisions, laws, rights, regulations, or social reforms.
   - Avoid purely factual stories (accidents, appointments, sports results) where there is no debate.
2. Generate the full debate card content for that story.

STRICT OUTPUT RULES:
1. Respond with ONLY a raw JSON object. No markdown, no code fences, no explanation.
2. The JSON must contain EXACTLY these keys:
   "chosen_index"    – Integer (1-{len(candidates)}): which candidate you chose.
   "title"           – A punchy, conflict-framing headline for the debate card (max 80 chars).
                       Format: "[Subject] [verb phrase that implies a split]"
                       Examples: "Aadhaar-linked SIM cards split the country"
                                 "New farm law ignites a national standoff"
   "description"     – One sentence that frames the two sides of the debate (max 120 chars).
                       Example: "National security and digital rights collide in India's biggest identity debate."
   "tags"            – A JSON array of 2-3 SHORT category-style labels (each max 12 chars).
                       Use ONLY theme labels like "Policy", "Privacy", "Rights", "Law",
                       "Economy", "Technology", "Health", "Education", "Security", "Reform".
   "argument_for"    – The strongest 1-2 sentence argument IN FAVOUR of the policy/action.
                       Steel-man this side — make it genuinely compelling.
   "argument_against"– The strongest 1-2 sentence argument AGAINST the policy/action.
                       Steel-man this side — make it genuinely compelling.

CANDIDATE ARTICLES:
{candidates_text}
Respond now with the raw JSON object only."""

    model_index = 0

    for attempt in range(AI_MAX_RETRIES + 1):
        current_model = AI_MODEL_FALLBACK_CHAIN[model_index]
        try:
            completion = model.chat.completions.create(
                model=current_model,
                messages=[
                    {
                        "role": "system",
                        "content": (
                            "You are a senior news editor specialising in debate and opinion. "
                            "You always respond with raw JSON only — "
                            "no markdown fences, no text outside the JSON object."
                        ),
                    },
                    {
                        "role": "user",
                        "content": prompt,
                    },
                ],
                temperature=0.4,
                max_completion_tokens=1024,
                top_p=1,
                stream=True,
                stop=None,
                extra_body={"chat_template_kwargs":{"enable_thinking":True},"reasoning_budget":1024},
                timeout=60.0,
            )

            raw_text = ""
            for chunk in completion:
                if not chunk.choices:
                    continue
                delta_content = chunk.choices[0].delta.content
                if delta_content:
                    raw_text += delta_content
            cleaned = (
                raw_text.strip()
                .removeprefix("```json")
                .removeprefix("```")
                .removesuffix("```")
                .strip()
            )
            parsed = json.loads(cleaned)

            # Validate keys
            missing = REQUIRED_DIVIDE_KEYS - parsed.keys()
            if missing:
                raise ValueError(f"Missing keys: {missing}")

            chosen_index = int(parsed["chosen_index"]) - 1
            if not (0 <= chosen_index < len(candidates)):
                chosen_index = 0

            chosen_article = candidates[chosen_index]
            tags = parsed.get("tags", [])
            if isinstance(tags, str):
                tags = [t.strip() for t in tags.split(",")]

            logger.info("[Divide] Debate card generated successfully using model: %s", current_model)

            return {
                "title":              str(parsed["title"]),
                "description":        str(parsed["description"]),
                "tags":               [str(t) for t in tags[:3]],
                "argument_for":       str(parsed["argument_for"]),
                "argument_against":   str(parsed["argument_against"]),
                "source_article_url": chosen_article.get("url", ""),
                "category":           chosen_article.get("category", ""),
                "image_url":          chosen_article.get("image_url", ""),
            }

        except Exception as exc:
            backoff = min(AI_BASE_BACKOFF_SECONDS * (2 ** attempt), AI_MAX_BACKOFF_SECONDS)
            is_last = attempt >= AI_MAX_RETRIES
            
            if not is_last:
                next_model_idx = (model_index + 1) % len(AI_MODEL_FALLBACK_CHAIN)
                logger.warning(
                    "[Divide] Attempt %d/%d failed. Switching from %s to %s in %.1f s. Error: %s",
                    attempt + 1, AI_MAX_RETRIES + 1, current_model, AI_MODEL_FALLBACK_CHAIN[next_model_idx], backoff, exc
                )
                model_index = next_model_idx
                time.sleep(backoff)
            else:
                logger.error("[Divide] All attempts exhausted. Debate generation failed. Error: %s", exc)

    return None


# ---------------------------------------------------------------------------
# Main orchestrator
# ---------------------------------------------------------------------------

def extract_and_save_divide(db_client: Client, llm_model: Any = None) -> bool:
    """
    Selects 1 debate-worthy topic, generates debate card, and saves to database.
    """
    logger.info("═══ The Divide — extraction started ═══")

    if _today_divide_exists(db_client):
        logger.info("[Divide] Today's topic already exists in the database — skipping.")
        return False

    all_candidates = fetch_divide_candidates(db_client)
    if not all_candidates:
        logger.warning("[Divide] No candidates found — skipping.")
        return False

    top_candidates = select_top_divide_candidates(all_candidates, DIVIDE_CANDIDATE_POOL)
    if not top_candidates:
        logger.warning("[Divide] Could not select candidates — skipping.")
        return False

    if llm_model is None:
        try:
            llm_model = initialize_llm()
        except Exception as exc:
            logger.error("[Divide] LLM initialization failed: %s", exc)
            return False

    logger.info("[Divide] Sending %d candidates to LLM for debate topic selection…", len(top_candidates))
    divide_data = generate_divide_with_llm(top_candidates, llm_model)
    if divide_data is None:
        logger.warning("[Divide] Generation failed — skipping.")
        return False

    success = save_divide(db_client, divide_data)
    logger.info("═══ The Divide Curation — complete (Success: %s) ═══", success)
    return success
