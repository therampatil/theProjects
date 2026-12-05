"""
processor.py
------------
AI Processing Module for the News Curation Agent.

Uses the ``groq`` SDK with the ``groq/compound`` model (streaming).
The compound model has built-in web_search, code_interpreter, and
visit_website tools, giving it live context beyond its training cut-off.

Streaming design
~~~~~~~~~~~~~~~~
Groq's compound model is called with ``stream=True``.  Each streamed delta
chunk is appended to a buffer; when the stream closes the full buffer is
JSON-parsed.  This keeps memory usage flat and avoids a single large
blocking HTTP call.

Retry & rate-limit handling
~~~~~~~~~~~~~~~~~~~~~~~~~~~
``analyze_article()`` automatically retries up to ``AI_MAX_RETRIES`` times
(configured in config.py).  On a rate-limit error the code parses the
"Please try again in Xs" value from the API error message and sleeps for
exactly that long (plus a small buffer) before retrying.  All other errors
use exponential back-off capped at ``AI_MAX_BACKOFF_SECONDS``.

On success, ``analyze_article()`` returns:
    { "clean_title": str, "overview": str }

On failure it returns None so the caller can skip without crashing.
"""

from __future__ import annotations

import json
import logging
import os
import re
import textwrap
import time
from typing import Any

from openai import OpenAI
import openai

from config import (
    AI_BASE_BACKOFF_SECONDS,
    AI_MAX_BACKOFF_SECONDS,
    AI_MAX_RETRIES,
    AI_RATE_LIMIT_BUFFER_SECONDS,
)

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Types
# ---------------------------------------------------------------------------

# Raw article dict produced by the fetching layer.
RawArticle = dict[str, str]

# Structured analysis dict produced by this module.
AnalysisResult = dict[str, Any]

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Ordered list of NVIDIA NIM models to try, from most-preferred to least.
#
# Priority:
#   1. meta/llama-3.3-70b-instruct      — strict JSON, fast, primary choice
#   2. nvidia/nemotron-3-super-120b-a12b — massive MoE, fallback when #1 is rate-limited
#
# When a rate-limit error is hit on the current model, ``analyze_article``
# automatically advances to the next model in this list for that article.
# The model index resets to 0 for the next article so the preferred model
# is always tried first.
AI_MODEL_FALLBACK_CHAIN: list[str] = [
    "nvidia/nemotron-3-super-120b-a12b",
    "nvidia/llama-3.3-nemotron-super-49b-v1.5"
]

# Convenience alias — the primary/preferred model.
AI_MODEL: str = AI_MODEL_FALLBACK_CHAIN[0]

# Compound tools are only supported on compound-beta; standard chat models
# use plain chat completions without tool declarations.
_COMPOUND_TOOLS: dict = {
    "tools": {
        "enabled_tools": ["web_search", "code_interpreter", "visit_website"]
    }
}

# Keys that MUST be present in every valid LLM response.
REQUIRED_LLM_KEYS: frozenset[str] = frozenset({
    "clean_title", "overview", "topic_of_news"
})

# Hard cap on the content_snippet injected into the prompt.
# Acts as a safety net for snippets that arrive via RSS fallback or any path
# that bypasses cleaner.py's own cap.
# Must stay in sync with cleaner._MAX_SNIPPET_CHARS.
_MAX_SNIPPET_PROMPT_CHARS: int = 800

# ---------------------------------------------------------------------------
# LLM initialisation
# ---------------------------------------------------------------------------


def initialize_llm() -> OpenAI:
    """
    Load the NVIDIA API key from the environment and return a configured
    ``OpenAI`` client instance ready for inference against NVIDIA NIM.

    The API key is expected in the ``NVIDIA_API_KEY`` environment variable,
    which should be set in the project's ``.env`` file and loaded by
    ``python-dotenv`` before this function is called.

    Returns
    -------
    openai.OpenAI
        A fully initialised OpenAI client pointing to integrate.api.nvidia.com.

    Raises
    ------
    EnvironmentError
        If ``NVIDIA_API_KEY`` is not set in the environment.
    """
    api_key = os.getenv("NVIDIA_API_KEY")
    if not api_key or api_key == "your_nvidia_api_key_here":
        raise EnvironmentError(
            "NVIDIA_API_KEY is not set. "
            "Add it to your .env file and ensure load_dotenv() is called first."
        )

    client = OpenAI(
        base_url="https://integrate.api.nvidia.com/v1",
        api_key=api_key
    )
    logger.info(
        "[Processor] NVIDIA NIM client initialised. Model chain: %s",
        " → ".join(AI_MODEL_FALLBACK_CHAIN),
    )
    return client


# ---------------------------------------------------------------------------
# Prompt construction
# ---------------------------------------------------------------------------

def _build_prompt(article: RawArticle) -> str:
    """
    Construct the user message that will be sent to the Groq compound model.

    The prompt commands the model to respond with *only* a raw JSON object,
    forbids markdown fences, and specifies the exact keys required.

    Parameters
    ----------
    article : RawArticle
        The raw article dict with keys ``title``, ``url``, ``source``,
        and ``content_snippet``.

    Returns
    -------
    str
        The complete prompt string, ready to be sent to the model.
    """
    title   = article.get("title",           "N/A")
    source  = article.get("source",          "N/A")
    url     = article.get("url",             "N/A")
    snippet = article.get("content_snippet", "N/A")

    # Safety-net cap — cleaner.py already limits to _MAX_SNIPPET_CHARS, but
    # RSS fallback snippets or any other path could still be longer.
    if len(snippet) > _MAX_SNIPPET_PROMPT_CHARS:
        snippet = snippet[:_MAX_SNIPPET_PROMPT_CHARS]
        logger.debug(
            "  [Processor] Snippet trimmed to %d chars for prompt: %s",
            _MAX_SNIPPET_PROMPT_CHARS,
            title,
        )

    return textwrap.dedent(f"""
        You are a professional news analyst AI. Your sole task is to read the
        article information provided below and extract exactly two pieces of
        structured information from it.

        You may use your web_search or visit_website tools to gather additional
        context about the article if the snippet is thin — but only if needed.

        STRICT OUTPUT RULES — you MUST follow these without exception:
        1. Respond with ONLY a raw JSON object. No markdown, no code fences,
           no explanation, no greeting, no trailing text whatsoever.
        2. The JSON object must contain EXACTLY these three keys:
             "clean_title"      – Rewrite the original title into a strictly factual,
                                  calm, and declarative sentence. Remove all sensationalism,
                                  clickbait, or loaded adjectives.
             "overview"         – A concise 2-3 sentence summary of the event.
                                  You must strip away all loaded adjectives, political
                                  framing, and bias from the source snippet. Present
                                  only the verifiable facts in a neutral, AP-style tone.
             "topic_of_news"    – A 2-4 word high-level topic or category for this news
                                  (e.g., "AI Regulation", "Cricket", "Quarterly Earnings").
        3. STRICT OUTPUT FORMAT (JSON ONLY):
           You must return a single JSON object with exactly these keys:
             "clean_title"      – A concise, objective, factual title.
             "overview"         – The core factual summary (3-4 sentences max).
             "topic_of_news"    – The short topic tag.

        CRITICAL CONSTRAINTS:
        1. NO markdown formatting block around the JSON (e.g., do not output ```json ... ```)
        2. NO conversational text before or after the JSON.
        3. Values for clean_title, overview, and topic_of_news must be single strings.
        4. If the snippet is too short to infer a section, write a brief
           reasoned sentence rather than leaving the value empty.

        ARTICLE INFORMATION:
        Title:   {title}
        Source:  {source}
        URL:     {url}
        Snippet: {snippet}

        Respond now with the raw JSON object and nothing else.
    """).strip()


# ---------------------------------------------------------------------------
# Private helpers
# ---------------------------------------------------------------------------

# Regex to pull "Please try again in 17.5s" / "in 1m30s" style values
# from Groq rate-limit error messages.
_RETRY_AFTER_RE = re.compile(
    r"please try again in\s+"          # preamble
    r"(?:(\d+)m)?"                     # optional minutes group
    r"(\d+(?:\.\d+)?)s",               # seconds (required)
    re.IGNORECASE,
)


def _parse_retry_after(error_message: str) -> float | None:
    """
    Extract the suggested retry-after delay (in seconds) from a Groq
    rate-limit error string.

    Returns ``None`` if the pattern is not found.
    """
    match = _RETRY_AFTER_RE.search(error_message)
    if not match:
        return None
    minutes = float(match.group(1) or 0)
    seconds = float(match.group(2))
    return minutes * 60 + seconds


def _is_rate_limit_error(exc: Exception) -> bool:
    """Return True if ``exc`` looks like a NIM TPM / RPM rate-limit error."""
    if isinstance(exc, openai.RateLimitError):
        return True
    msg = str(exc).lower()
    return "rate limit" in msg or "429" in msg or "tokens per minute" in msg


# ---------------------------------------------------------------------------
# Core analysis function
# ---------------------------------------------------------------------------


def analyze_article(
    article: RawArticle,
    model: OpenAI,
) -> AnalysisResult | None:
    """
    Send a single article to the NIM LLM and return a structured
    analysis.  The call is streamed: delta chunks are accumulated into a
    buffer and the complete text is JSON-parsed once streaming finishes.

    Retry behaviour
    ~~~~~~~~~~~~~~~
    The function retries up to ``AI_MAX_RETRIES`` times (config.py):

    * **Rate-limit errors (429 / TPM):** The "Please try again in Xs" value
      is parsed from the error message.  The function sleeps for exactly
      that long plus ``AI_RATE_LIMIT_BUFFER_SECONDS`` before retrying.
    * **All other transient errors:** Exponential back-off is used —
      ``AI_BASE_BACKOFF_SECONDS * 2 ** attempt``, capped at
      ``AI_MAX_BACKOFF_SECONDS``.

    Parameters
    ----------
    article : RawArticle
        A dict with keys ``title``, ``url``, ``source``, ``content_snippet``,
        and ``category`` (as produced by the fetching layer).
    model : openai.OpenAI
        The initialised OpenAI client returned by :func:`initialize_llm`.

    Returns
    -------
    AnalysisResult | None
        A dict with keys ``clean_title`` and ``overview``
        on success, or ``None`` if all retries are exhausted.
    """
    title = article.get("title", "Unknown")
    logger.info("  [Processor] Analysing: \"%s\"", title)

    prompt = _build_prompt(article)

    # Index into AI_MODEL_FALLBACK_CHAIN; advances only on rate-limit errors.
    model_index = 0

    for attempt in range(AI_MAX_RETRIES + 1):  # attempt 0 is the first try
        current_model = AI_MODEL_FALLBACK_CHAIN[model_index]

        # ------------------------------------------------------------------
        # 1. Call the current model (plain chat — no compound tools on std models)
        # ------------------------------------------------------------------
        raw_text = ""
        api_error: Exception | None = None

        try:
            completion = model.chat.completions.create(
                model=current_model,
                messages=[
                    {
                        "role": "system",
                        "content": (
                            "You always respond with raw JSON only. "
                            "Never use markdown fences or any text outside the JSON object."
                        ),
                    },
                    {
                        "role": "user",
                        "content": prompt,
                    },
                ],
                temperature=0.7,
                max_completion_tokens=1024,
                top_p=1,
                stream=True,
                stop=None,
                extra_body={"chat_template_kwargs":{"enable_thinking":True},"reasoning_budget":1024},
                timeout=60.0,
            )

            for chunk in completion:
                if not chunk.choices:
                    continue
                delta_content = chunk.choices[0].delta.content
                if delta_content:
                    raw_text += delta_content

        except Exception as exc:
            api_error = exc

        # ------------------------------------------------------------------
        # 2. Handle API errors — rate-limit triggers model switch first
        # ------------------------------------------------------------------
        if api_error is not None:
            is_last_attempt = attempt >= AI_MAX_RETRIES

            if _is_rate_limit_error(api_error):
                # Try the next model in the chain before falling back to sleep.
                next_model_index = model_index + 1
                if next_model_index < len(AI_MODEL_FALLBACK_CHAIN):
                    next_model = AI_MODEL_FALLBACK_CHAIN[next_model_index]
                    logger.warning(
                        "  [Processor] Rate limit on \"%s\" using %s "
                        "(attempt %d/%d) — switching to %s…",
                        title,
                        current_model,
                        attempt + 1,
                        AI_MAX_RETRIES + 1,
                        next_model,
                    )
                    model_index = next_model_index
                    # No sleep needed — we're just switching models.
                    continue

                # All models exhausted — parse wait hint and sleep.
                wait = _parse_retry_after(str(api_error))
                if wait is not None:
                    wait += AI_RATE_LIMIT_BUFFER_SECONDS
                else:
                    wait = min(
                        AI_BASE_BACKOFF_SECONDS * (2 ** attempt),
                        AI_MAX_BACKOFF_SECONDS,
                    )

                if is_last_attempt:
                    logger.warning(
                        "  [Processor] Rate limit on \"%s\" — all models and "
                        "retries exhausted. Skipping.",
                        title,
                    )
                    return None

                logger.warning(
                    "  [Processor] All models rate-limited for \"%s\" "
                    "(attempt %d/%d) — waiting %.1f s then retrying from %s…",
                    title,
                    attempt + 1,
                    AI_MAX_RETRIES + 1,
                    wait,
                    AI_MODEL_FALLBACK_CHAIN[0],
                )
                model_index = 0  # reset to preferred model after the sleep
                time.sleep(wait)
                continue

            else:
                # Non-rate-limit error (network blip, auth, etc.)
                backoff = min(
                    AI_BASE_BACKOFF_SECONDS * (2 ** attempt),
                    AI_MAX_BACKOFF_SECONDS,
                )

                if is_last_attempt:
                    logger.warning(
                        "  [Processor] API error for \"%s\" [%s] — "
                        "all %d retries exhausted. Error: %s",
                        title,
                        current_model,
                        AI_MAX_RETRIES,
                        api_error,
                    )
                    return None

                logger.warning(
                    "  [Processor] API error for \"%s\" [%s] "
                    "(attempt %d/%d) — retrying in %.1f s. Error: %s",
                    title,
                    current_model,
                    attempt + 1,
                    AI_MAX_RETRIES + 1,
                    backoff,
                    api_error,
                )
                time.sleep(backoff)
                continue

        # ------------------------------------------------------------------
        # 3. Guard against empty responses
        # ------------------------------------------------------------------
        if not raw_text.strip():
            is_last_attempt = attempt >= AI_MAX_RETRIES
            backoff = min(
                AI_BASE_BACKOFF_SECONDS * (2 ** attempt),
                AI_MAX_BACKOFF_SECONDS,
            )

            if is_last_attempt:
                logger.warning(
                    "  [Processor] Empty response for \"%s\" [%s] — "
                    "all %d retries exhausted. Skipping.",
                    title,
                    current_model,
                    AI_MAX_RETRIES,
                )
                return None

            logger.warning(
                "  [Processor] Empty response for \"%s\" [%s] "
                "(attempt %d/%d) — retrying in %.1f s…",
                title,
                current_model,
                attempt + 1,
                AI_MAX_RETRIES + 1,
                backoff,
            )
            time.sleep(backoff)
            continue

        # ------------------------------------------------------------------
        # 4. Parse the JSON response
        # ------------------------------------------------------------------
        try:
            cleaned = (
                raw_text.strip()
                .removeprefix("```json")
                .removeprefix("```")
                .removesuffix("```")
                .strip()
            )
            parsed: dict = json.loads(cleaned)
        except json.JSONDecodeError as exc:
            is_last_attempt = attempt >= AI_MAX_RETRIES
            backoff = min(
                AI_BASE_BACKOFF_SECONDS * (2 ** attempt),
                AI_MAX_BACKOFF_SECONDS,
            )

            if is_last_attempt:
                logger.warning(
                    "  [Processor] JSON parse failed for \"%s\" [%s] — "
                    "all %d retries exhausted. Raw: %r. Error: %s",
                    title,
                    current_model,
                    AI_MAX_RETRIES,
                    raw_text[:200],
                    exc,
                )
                return None

            logger.warning(
                "  [Processor] JSON parse failed for \"%s\" [%s] "
                "(attempt %d/%d) — retrying in %.1f s. Error: %s",
                title,
                current_model,
                attempt + 1,
                AI_MAX_RETRIES + 1,
                backoff,
                exc,
            )
            time.sleep(backoff)
            continue

        # ------------------------------------------------------------------
        # 5. Validate required keys
        # ------------------------------------------------------------------
        if not REQUIRED_LLM_KEYS.issubset(parsed.keys()):
            missing = REQUIRED_LLM_KEYS - parsed.keys()
            logger.error("[processor] Missing LLM keys: %s", missing)
            return None

        # Standardize strings, clean up boolean
        sanitized = {
            "clean_title":       str(parsed["clean_title"]),
            "overview":          str(parsed["overview"]),
            "topic_of_news":     str(parsed["topic_of_news"]),
        }

        # ------------------------------------------------------------------
        # 6. Return the structured result
        # ------------------------------------------------------------------
        logger.info(
            "  [Processor] Successfully analysed: \"%s\" [model: %s]",
            title,
            current_model,
        )
        return sanitized

    # Should never reach here, but satisfies the type checker.
    return None


# ---------------------------------------------------------------------------
# Maharashtra Marathi Prompt & Analysis
# ---------------------------------------------------------------------------

def _build_maharashtra_prompt(article: RawArticle) -> str:
    """
    Construct the user message commanding the LLM to analyze the Marathi news
    article and produce clean, neutral, strictly MARATHI output in JSON.
    """
    title   = article.get("title",           "N/A")
    source  = article.get("source",          "N/A")
    url     = article.get("url",             "N/A")
    snippet = article.get("content_snippet", "N/A")

    if len(snippet) > _MAX_SNIPPET_PROMPT_CHARS:
        snippet = snippet[:_MAX_SNIPPET_PROMPT_CHARS]

    return textwrap.dedent(f"""
        तुम्ही एक निष्पक्ष आणि व्यावसायिक मराठी वृत्त विश्लेषक AI आहात.
        खाली दिलेल्या मराठी बातमीचे विश्लेषण करून फक्त आणि फक्त कच्चा JSON ऑब्जेक्ट स्वरूपात उत्तर द्या.
        सर्व मजकूर अनिवार्यपणे शुद्ध, प्रमाण मराठीत (देवनागरी लिपीत) असावा.

        कडक नियम (STRICT OUTPUT RULES):
        1. केवळ कच्चा JSON (raw JSON) परत करा. कोणतीही अतिरिक्त वाक्ये, प्रस्तावना किंवा स्पष्टीकरण देऊ नका.
        2. JSON मध्ये खालील तीन की (keys) असणे अनिवार्य आहे:
             "clean_title"      – मूळ शीर्षकाचे वस्तुनिष्ठ, शांत आणि सनसनाटीरहित शुद्ध मराठी शीर्षक.
             "overview"         – घटनेचा २-३ वाक्यांत तटस्थ, वस्तुनिष्ठ आणि महत्त्वाचा सारांश (शुद्ध मराठीत).
             "topic_of_news"    – २-४ शब्दांचा मुख्य विषय किंवा टॅग (उदा. "दुष्काळ", "राजकारण", "पायाभूत सुविधा", "गुन्हेगारी").
        3. कोणताही मार्कडाउन ब्लॉक वापरू नका (उदा. ```json वापरू नका).
        4. सर्व मूल्ये (values) स्ट्रिंग स्वरूपात असावीत.

        बातमीची माहिती (ARTICLE INFORMATION):
        शीर्षक (Title):   {title}
        स्रोत (Source):  {source}
        URL:             {url}
        तपशील (Snippet): {snippet}

        आता फक्त raw JSON ऑब्जेक्ट परत करा.
    """).strip()


def analyze_maharashtra_article(
    article: RawArticle,
    model: OpenAI,
) -> AnalysisResult | None:
    """
    Analyze a Marathi news article with NVIDIA NIM LLM, producing structured
    summaries and clean headlines strictly in the Marathi language.

    Parameters
    ----------
    article : RawArticle
        Article dict with keys title, url, source, content_snippet.
    model : openai.OpenAI
        Configured OpenAI client.

    Returns
    -------
    AnalysisResult | None
        Dict with 'clean_title', 'overview', and 'topic_of_news' in Marathi,
        or None if processing fails.
    """
    title = article.get("title", "Unknown")
    logger.info("  [Processor-MH] Analysing Marathi article: \"%s\"", title[:50])

    prompt = _build_maharashtra_prompt(article)
    model_index = 0

    for attempt in range(AI_MAX_RETRIES + 1):
        current_model = AI_MODEL_FALLBACK_CHAIN[model_index]
        raw_text = ""
        api_error: Exception | None = None

        try:
            completion = model.chat.completions.create(
                model=current_model,
                messages=[
                    {
                        "role": "system",
                        "content": (
                            "You are a professional Marathi news editor. "
                            "You always respond with raw JSON only. All string values MUST be in pure Marathi (Devanagari script). "
                            "Never use markdown fences or any text outside the JSON object."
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
                extra_body={"chat_template_kwargs": {"enable_thinking": True}, "reasoning_budget": 1024},
                timeout=60.0,
            )

            for chunk in completion:
                if not chunk.choices:
                    continue
                delta_content = chunk.choices[0].delta.content
                if delta_content:
                    raw_text += delta_content

        except Exception as exc:
            api_error = exc

        # Handle API errors
        if api_error is not None:
            is_last_attempt = attempt >= AI_MAX_RETRIES

            if _is_rate_limit_error(api_error):
                next_model_index = model_index + 1
                if next_model_index < len(AI_MODEL_FALLBACK_CHAIN):
                    next_model = AI_MODEL_FALLBACK_CHAIN[next_model_index]
                    logger.warning(
                        "  [Processor-MH] Rate limit on \"%s\" using %s — switching to %s…",
                        title[:40], current_model, next_model,
                    )
                    model_index = next_model_index
                    continue

                wait = _parse_retry_after(str(api_error))
                if wait is not None:
                    wait += AI_RATE_LIMIT_BUFFER_SECONDS
                else:
                    wait = min(AI_BASE_BACKOFF_SECONDS * (2 ** attempt), AI_MAX_BACKOFF_SECONDS)

                if is_last_attempt:
                    logger.warning("  [Processor-MH] Rate limit — retries exhausted: %s", title[:40])
                    return None

                time.sleep(wait)
                model_index = 0
                continue
            else:
                backoff = min(AI_BASE_BACKOFF_SECONDS * (2 ** attempt), AI_MAX_BACKOFF_SECONDS)
                if is_last_attempt:
                    logger.warning("  [Processor-MH] API error — retries exhausted: %s", api_error)
                    return None
                time.sleep(backoff)
                continue

        if not raw_text.strip():
            if attempt >= AI_MAX_RETRIES:
                return None
            time.sleep(AI_BASE_BACKOFF_SECONDS * (2 ** attempt))
            continue

        # Parse JSON
        try:
            cleaned = (
                raw_text.strip()
                .removeprefix("```json")
                .removeprefix("```")
                .removesuffix("```")
                .strip()
            )
            parsed: dict = json.loads(cleaned)
        except json.JSONDecodeError as exc:
            if attempt >= AI_MAX_RETRIES:
                logger.warning("  [Processor-MH] JSON parse failed: %s (Raw: %r)", exc, raw_text[:100])
                return None
            time.sleep(AI_BASE_BACKOFF_SECONDS * (2 ** attempt))
            continue

        if not REQUIRED_LLM_KEYS.issubset(parsed.keys()):
            missing = REQUIRED_LLM_KEYS - parsed.keys()
            logger.error("  [Processor-MH] Missing required keys: %s", missing)
            return None

        sanitized = {
            "clean_title":    str(parsed["clean_title"]),
            "overview":       str(parsed["overview"]),
            "topic_of_news":  str(parsed["topic_of_news"]),
        }

        logger.info(
            "  [Processor-MH] Successfully analysed Marathi article: \"%s\"",
            sanitized["clean_title"][:50],
        )
        return sanitized

    return None

