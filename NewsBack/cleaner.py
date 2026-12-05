"""
cleaner.py
----------
HTML content-cleaning layer for the News Curation Agent.

Uses ``trafilatura`` to fetch a web page and extract the main article body,
then uses ``sumy`` (LexRank algorithm) to distil that body down to the 7
most important sentences, and finally hard-caps the result at
``_MAX_SNIPPET_CHARS`` characters before returning — keeping the token cost
predictable regardless of sentence length.

Public API
~~~~~~~~~~
- ``extract_clean_body(url)`` → ``str | None``
- ``extract_clean_body_with_raw(url)`` → ``tuple[str | None, str | None]``
- ``compute_content_hash(text)`` → ``str``
"""

from __future__ import annotations

import hashlib
import logging

import trafilatura

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# trafilatura extraction settings — keep only the core body text.
_EXTRACTION_OPTS: dict = dict(
    include_comments=False,
    include_tables=False,
    include_images=False,
    include_links=False,
    deduplicate=True,
    favor_recall=False,       # prefer precision — less noise
)

# Maximum seconds to wait when downloading a page.
_DOWNLOAD_TIMEOUT: int = 15

# Number of sentences LexRank will select as the "highlight reel".
# Reduced from 10 → 7: fewer sentences means shorter output before the
# hard cap is even applied, saving NLP compute time too.
_SUMMARY_SENTENCES: int = 7

# Hard character cap applied to the LexRank output before returning.
# This is the primary token-spend control: no snippet ever sent to the
# LLM will exceed this length, regardless of sentence length variation.
# 800 chars ≈ ~200 tokens — enough context for Gemini to analyse well.
_MAX_SNIPPET_CHARS: int = 800

# Fallback character limit used when NLP summarisation fails entirely.
# Matches _MAX_SNIPPET_CHARS so the fallback path is equally lean.
_FALLBACK_CHARS: int = 800

# ---------------------------------------------------------------------------
# Lazy NLTK bootstrap (punkt tokenizer data required by sumy)
# ---------------------------------------------------------------------------

_nltk_initialized = False

def _ensure_nltk_punkt() -> None:
    """Download the NLTK 'punkt' tokenizer data if not already present."""
    global _nltk_initialized
    if _nltk_initialized:
        return
    import nltk
    try:
        nltk.data.find("tokenizers/punkt")
    except (LookupError, Exception):
        try:
            nltk.download("punkt", quiet=True)
        except Exception:
            pass
    try:
        nltk.data.find("tokenizers/punkt_tab")
    except (LookupError, Exception):
        try:
            nltk.download("punkt_tab", quiet=True)
        except Exception:
            pass
    _nltk_initialized = True

# ---------------------------------------------------------------------------
# Public function
# ---------------------------------------------------------------------------

def extract_clean_body(url: str) -> str | None:
    """
    Fetch ``url``, extract the main article prose with trafilatura, then
    condense it to the 10 most important sentences using LexRank (sumy).

    Parameters
    ----------
    url : str
        Full URL of the news article to clean.

    Returns
    -------
    str | None
        A condensed "highlight reel" of the article body (~10 key sentences),
        or ``None`` if the page could not be downloaded / no content found.

    Notes
    -----
    If the NLP summarisation step raises any exception the function falls back
    to returning the first ``_FALLBACK_CHARS`` characters of the raw
    trafilatura output rather than failing entirely.
    """
    snippet, _ = extract_clean_body_with_raw(url)
    return snippet


# ---------------------------------------------------------------------------
# Dual-return variant (preserves raw text for the raw_articles table)
# ---------------------------------------------------------------------------

def extract_clean_body_with_raw(url: str) -> tuple[str | None, str | None]:
    """
    Fetch ``url``, extract the main article body, and return BOTH the
    condensed summary AND the raw full body text.

    Parameters
    ----------
    url : str
        Full URL of the news article.

    Returns
    -------
    tuple[str | None, str | None]
        ``(cleaned_snippet, raw_body)`` — the cleaned/summarised version and
        the full raw extracted text.  Either may be None on failure.
    """
    if not url:
        return None, None

    # ── Step 1: Download ────────────────────────────────────────────
    try:
        downloaded = trafilatura.fetch_url(url)
    except Exception as exc:
        logger.warning("  [Cleaner] Failed to download %s — Error: %s", url, exc)
        return None, None

    if downloaded is None:
        logger.warning("  [Cleaner] No HTML returned for %s", url)
        return None, None

    # ── Step 2: Extract main body with trafilatura ──────────────────
    try:
        body_text = trafilatura.extract(downloaded, **_EXTRACTION_OPTS)
    except Exception as exc:
        logger.warning("  [Cleaner] Extraction failed for %s — Error: %s", url, exc)
        return None, None

    if not body_text:
        logger.info("  [Cleaner] No main content detected for %s", url)
        return None, None

    raw_body = body_text  # preserve the full raw text

    # ── Step 3: NLP extractive summarisation (LexRank) ──────────────
    try:
        from sumy.parsers.plaintext import PlaintextParser
        from sumy.nlp.tokenizers import Tokenizer
        from sumy.summarizers.lex_rank import LexRankSummarizer
        _ensure_nltk_punkt()
        parser     = PlaintextParser.from_string(body_text, Tokenizer("english"))
        summarizer = LexRankSummarizer()
        sentences  = summarizer(parser.document, sentences_count=_SUMMARY_SENTENCES)
        condensed  = " ".join(str(s) for s in sentences)

        if not condensed.strip():
            raise ValueError("LexRank returned empty summary")

        final = condensed[:_MAX_SNIPPET_CHARS]
        return final, raw_body

    except Exception:
        return body_text[:_FALLBACK_CHARS], raw_body


# ---------------------------------------------------------------------------
# Content fingerprinting (SHA-256 hash for dedup)
# ---------------------------------------------------------------------------

def compute_content_hash(text: str) -> str:
    """
    Compute a SHA-256 hash of the given text for content-level deduplication.

    The text is lowered and whitespace-normalized before hashing so that
    trivial formatting differences don't produce different hashes.

    Parameters
    ----------
    text : str
        The article body text to hash.

    Returns
    -------
    str
        A 64-character hex SHA-256 digest.
    """
    normalised = " ".join(text.lower().split())
    return hashlib.sha256(normalised.encode("utf-8")).hexdigest()
