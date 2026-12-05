"""
language_detector.py
--------------------
Lightweight, accurate, and deterministic language detection for news articles,
specifically engineered to detect and differentiate Marathi (mr) from Hindi (hi),
English (en), and other languages.

Features
~~~~~~~~
- Zero external dependencies: pure Python standard library (re, unicodedata).
- Devanagari Unicode script analysis (U+0900 to U+097F).
- Unique Marathi phoneme/character analysis: 'ळ' (U+0933, DEVANAGARI LETTER LLA),
  which is native to Marathi and absent from standard Hindi.
- Vocabulary analysis: distinctive Marathi grammatical markers, auxiliary verbs,
  postpositions, and pronouns vs Hindi equivalents.
- Morphological inflection analysis: Marathi nominal and verbal suffixes
  (e.g., -च्या, -ची, -चे, -वरून, -तील, -कडून).

Public API
~~~~~~~~~~
- detect_language(text) -> str
    Returns 'mr' (Marathi), 'hi' (Hindi), 'en' (English), or 'unknown'.
- is_marathi(text) -> bool
    Returns True if the text is verified to be in the Marathi language.
- get_language_details(text) -> dict
    Returns detailed diagnostics including script counts, word matches, and confidence.
"""

from __future__ import annotations

import logging
import re
import unicodedata
from typing import Any

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

# Marathi-specific character: 'ळ' (Devanagari LLA, U+0933)
MARATHI_UNIQUE_CHARS: frozenset[str] = frozenset({"\u0933"})

# Core distinctive Marathi words (auxiliaries, postpositions, pronouns, verbs)
MARATHI_STOPWORDS: frozenset[str] = frozenset({
    # Auxiliaries & Negation
    "आहे", "आहेत", "होते", "होती", "होता", "होणार", "नाही", "नाहीत", "नसल्याचे", "नव्हते",
    # Conjunctions & Connectors
    "आणि", "किंवा", "पण", "मात्र", "जर", "तर", "कारण", "म्हणून", "तसेच", "अथवा",
    # Pronouns & Deictics
    "यांनी", "त्यांनी", "आपण", "आम्ही", "तुम्ही", "त्यांच्या", "यांच्या", "असा", "अशी", "असे",
    "येथे", "तेथे", "कुठे", "कधी", "कसे", "कोण", "काय", "काही", "सर्व",
    # Postpositions & Inflexions (independent or split)
    "च्या", "ची", "चे", "चा", "वरून", "कडून", "मध्ये", "मुळे", "साठी", "बद्दल", "पासून", "प्रमाणे",
    # Common Verbs & Participles
    "केली", "केले", "केला", "करण्यात", "म्हणाले", "सांगितले", "दिली", "दिला", "दिले",
    "झाली", "झाला", "झाले", "घेऊन", "येणार", "करणार", "गेली", "गेला", "गेले", "आला", "आली", "आले",
    "विचारले", "पाहिले", "ठरवले", "दिलेल्या", "केलेल्या", "घेतलेल्या",
    # Geographic & Sociopolitical context
    "महाराष्ट्र", "मुंबई", "पुणे", "ठाणे", "नागपूर", "नाशिक", "छत्रपती", "संभाजीनगर",
    "कोल्हापूर", "सोलापूर", "सातारा", "सांगली", "लातूर", "नांदेड", "अमरावती", "जळगाव",
    "शेतकरी", "मंत्रालयात", "राज्यात", "सरकारने", "पोलिसांनी", "मंत्र्यांनी",
})

# Suffixes common in Marathi inflected words
MARATHI_SUFFIXES: tuple[str, ...] = (
    "च्या", "ची", "चे", "च्याने", "तील", "मधून", "वरून", "कडे", "नुसार", "मध्ये", "साठी", "मुळे",
)

# Common distinctive Hindi words (used to contrast against Marathi)
HINDI_STOPWORDS: frozenset[str] = frozenset({
    # Auxiliaries & Negation
    "है", "हैं", "था", "थी", "थे", "होगा", "होगी", "होंगे", "नहीं", "रहता", "रहती",
    # Conjunctions
    "और", "लेकिन", "या", "अगर", "तो", "क्योंकि", "इसलिए", "किंतु", "परंतु",
    # Pronouns & Prepositions
    "उसने", "उन्होंने", "इसका", "उसका", "हम", "तुम", "आप", "का", "के", "की", "में", "से", "को", "पर", "लिए",
    # Verbs
    "कहा", "किया", "गया", "गई", "गए", "हुआ", "हुई", "हुए", "रहा", "रही", "रहे", "सकता", "सकती", "सकते",
    # Questions & Deictics
    "यहाँ", "वहाँ", "कहाँ", "कैसे", "कब", "क्या",
})


# ---------------------------------------------------------------------------
# Detection Functions
# ---------------------------------------------------------------------------

def get_language_details(text: str) -> dict[str, Any]:
    """
    Compute detailed linguistic diagnostics on the input text.

    Parameters
    ----------
    text : str
        Input string (headline, snippet, or full article text).

    Returns
    -------
    dict
        Diagnostics including detected language, script breakdown,
        matched Marathi/Hindi words, presence of 'ळ', and relative scores.
    """
    if not text or not text.strip():
        return {
            "language": "unknown",
            "is_marathi": False,
            "devanagari_count": 0,
            "latin_count": 0,
            "total_alpha": 0,
            "has_lla": False,
            "mr_matches": [],
            "hi_matches": [],
            "mr_score": 0,
            "hi_score": 0,
        }

    normalized = unicodedata.normalize("NFKC", text)

    total_alpha = sum(1 for c in normalized if c.isalpha())
    if total_alpha == 0:
        return {
            "language": "unknown",
            "is_marathi": False,
            "devanagari_count": 0,
            "latin_count": 0,
            "total_alpha": 0,
            "has_lla": False,
            "mr_matches": [],
            "hi_matches": [],
            "mr_score": 0,
            "hi_score": 0,
        }

    devanagari_count = sum(1 for c in normalized if "\u0900" <= c <= "\u097F" and c.isalpha())
    latin_count = sum(1 for c in normalized if ("a" <= c <= "z" or "A" <= c <= "Z"))

    # Predominantly Latin script -> English
    if (latin_count / total_alpha) > 0.6:
        return {
            "language": "en",
            "is_marathi": False,
            "devanagari_count": devanagari_count,
            "latin_count": latin_count,
            "total_alpha": total_alpha,
            "has_lla": False,
            "mr_matches": [],
            "hi_matches": [],
            "mr_score": 0,
            "hi_score": 0,
        }

    # Less than 20% Devanagari characters -> Not Marathi/Hindi
    if (devanagari_count / total_alpha) < 0.2:
        return {
            "language": "unknown",
            "is_marathi": False,
            "devanagari_count": devanagari_count,
            "latin_count": latin_count,
            "total_alpha": total_alpha,
            "has_lla": False,
            "mr_matches": [],
            "hi_matches": [],
            "mr_score": 0,
            "hi_score": 0,
        }

    # Tokenize Devanagari words
    words = re.findall(r"[\u0900-\u097F]+", normalized)
    word_set = set(words)

    # Check for Marathi unique character 'ळ'
    has_lla = any(c in MARATHI_UNIQUE_CHARS for c in normalized)

    # Vocabulary overlap
    mr_matches = list(word_set.intersection(MARATHI_STOPWORDS))
    hi_matches = list(word_set.intersection(HINDI_STOPWORDS))

    # Inflection suffixes in Marathi
    mr_suffix_count = sum(1 for w in words if len(w) > 3 and w.endswith(MARATHI_SUFFIXES))

    mr_score = len(mr_matches) * 2 + (4 if has_lla else 0) + mr_suffix_count
    hi_score = len(hi_matches) * 2

    is_mr = False
    if mr_score > hi_score and (mr_score >= 2 or has_lla):
        language = "mr"
        is_mr = True
    elif hi_score > mr_score and hi_score >= 2:
        language = "hi"
    elif has_lla:
        language = "mr"
        is_mr = True
    elif (devanagari_count / total_alpha) >= 0.4:
        # Tie-breaker when both scores are low: if mr_score >= hi_score and no strong Hindi markers
        if mr_score >= hi_score and len(hi_matches) == 0:
            language = "mr"
            is_mr = True
        else:
            language = "hi" if hi_score > mr_score else "unknown"
    else:
        language = "unknown"

    return {
        "language": language,
        "is_marathi": is_mr,
        "devanagari_count": devanagari_count,
        "latin_count": latin_count,
        "total_alpha": total_alpha,
        "has_lla": has_lla,
        "mr_matches": mr_matches,
        "hi_matches": hi_matches,
        "mr_score": mr_score,
        "hi_score": hi_score,
    }


def detect_language(text: str) -> str:
    """
    Detect the primary language of the text.

    Parameters
    ----------
    text : str
        Text string to analyze.

    Returns
    -------
    str
        Language code: 'mr' (Marathi), 'hi' (Hindi), 'en' (English), or 'unknown'.
    """
    return get_language_details(text)["language"]


def is_marathi(text: str) -> bool:
    """
    Verify whether the provided text is in the Marathi language.

    Parameters
    ----------
    text : str
        Text string to check.

    Returns
    -------
    bool
        True if the text is identified as Marathi, False otherwise.
    """
    return get_language_details(text)["is_marathi"]
