"""On-demand AI analysis service.

Generates `analysis`, `context`, and `impact` for a news article.

Primary provider: NVIDIA NIM (openai/gpt-oss-20b) — fast, high reliability, excellent English & Marathi.
Secondary provider: NVIDIA NIM (meta/llama-3.2-11b-vision-instruct) — lightweight 11B backup.
Emergency fallback: Groq (openai/gpt-oss-20b).
"""

import json
import logging
import re
from typing import Optional

logger = logging.getLogger(__name__)

PRIMARY_NVIDIA_MODEL = "openai/gpt-oss-20b"
SECONDARY_NVIDIA_MODEL = "meta/llama-3.2-11b-vision-instruct"
GROQ_MODEL = "openai/gpt-oss-20b"


# ── Prompt builder ────────────────────────────────────────────────────────────

def _build_generation_prompt(
    title: str,
    overview: Optional[str],
    source: Optional[str],
    language: str = "en",
) -> str:
    context_block = ""
    if overview and overview.strip():
        context_block = f"\nOVERVIEW:\n{overview.strip()}\n"
    
    source_block = ""
    if source and source.strip():
        source_block = f"SOURCE: {source.strip()}\n"

    if language == "mr":
        return f"""You are a senior editorial intelligence analyst for Nez News.
The provided news article is in Marathi (मराठी).
You MUST generate the entire analysis breakdown STRICTLY in Marathi (मराठी भाषेत).
All text values in the JSON (background, whyThisHappened, timeline events, keyEntities, relatedStories, importantTerms, economic, whoIsAffected, shortTerm, longTerm, whatCouldHappenNext, crossSourceVerification, etc.) MUST be written in natural, fluent Marathi (देवनागरी लिपी).
Keep all text punchy, direct, and concise (1-2 sentences per field).
Generate 2-3 key timeline milestones and 2-3 key entities/terms in Marathi.
Start your response IMMEDIATELY with the character '{{' and end with '}}'. Do not include markdown codeblocks or thinking process.

{{
  "context": {{
    "background": "पार्श्वभूमीवर १-२ स्पष्ट वाक्ये मराठीत.",
    "whyThisHappened": "ही घटना का घडली किंवा घडामोडीचे कारण १-२ वाक्यात मराठीत.",
    "timeline": [
      {{"date": "महिना वर्ष किंवा वर्ष", "event": "महत्त्वाचा टप्पा मराठीत"}}
    ],
    "keyEntities": ["महत्त्वाची व्यक्ती/संस्था १", "महत्त्वाची व्यक्ती/संस्था २"],
    "relatedStories": ["संबंधित बातमी १", "संबंधित बातमी २"],
    "importantTerms": ["महत्त्वाची संज्ञा १", "महत्त्वाची संज्ञा २"]
  }},
  "impact": {{
    "economic": "आर्थिक किंवा बाजारावरील परिणाम मराठीत.",
    "whoIsAffected": "कोणावर परिणाम झाला किंवा कोणते घटक प्रभावित झाले.",
    "shortTerm": "नजीकच्या काळातील तात्काळ परिणाम मराठीत.",
    "longTerm": "दीर्घकालीन परिणाम किंवा धोरणात्मक महत्त्व मराठीत.",
    "whatCouldHappenNext": "पुढे काय घडू शकते - पुढील पाऊल किंवा अपेक्षित निर्णय."
  }},
  "analysis": {{
    "credibilityScore": 92,
    "sourceReliability": "High",
    "crossSourceVerification": "प्रमुख वृत्तवाहिन्या आणि वृत्तसंस्थांद्वारे पडताळणी",
    "biasLevel": "Low",
    "emotionalLanguage": "Low",
    "propagandaIndicators": "None Detected",
    "factConfidence": "High",
    "missingInformation": "Low",
    "sourcesUsed": ["{source or 'विश्वसनीय वृत्तसंस्था'}"]
  }}
}}

Guidelines:
- All descriptive text must be in Marathi script (देवनागरी).
- credibilityScore must be an integer between 0 and 100.
- Qualitative ratings (sourceReliability, biasLevel, emotionalLanguage, factConfidence, missingInformation) must be "High", "Medium", or "Low".
- If any specific field is not applicable, return an empty string "" or empty list [].

ARTICLE:
TITLE: {title}
{source_block}{context_block}

Respond with valid JSON only starting with '{{':"""

    return f"""You are a senior editorial intelligence analyst for Nez, a modern news app for young professionals.

Produce a concise, high-density structured JSON breakdown for this news article.
Keep all text punchy, direct, and concise (1-2 sentences per field).
Generate 2-3 key timeline milestones and 2-3 key entities/terms.
Start your response IMMEDIATELY with the character '{{' and end with '}}'. Do not include markdown codeblocks or thinking process.

{{
  "context": {{
    "background": "1-2 crisp sentences on foundational background.",
    "whyThisHappened": "1-2 crisp sentences on the catalyst or trigger event.",
    "timeline": [
      {{"date": "Month Year or Year", "event": "Concise description of milestone"}}
    ],
    "keyEntities": ["Entity 1", "Entity 2"],
    "relatedStories": ["Related Headline 1", "Related Headline 2"],
    "importantTerms": ["Term 1", "Term 2"]
  }},
  "impact": {{
    "economic": "Direct financial, market, or business consequence.",
    "whoIsAffected": "Key groups, demographics, or industries impacted.",
    "shortTerm": "Immediate next effect over the coming weeks.",
    "longTerm": "Strategic long-term implication over months or years.",
    "whatCouldHappenNext": "Expected next milestone, policy action, or response."
  }},
  "analysis": {{
    "credibilityScore": 92,
    "sourceReliability": "High",
    "crossSourceVerification": "Verified across major news wires",
    "biasLevel": "Low",
    "emotionalLanguage": "Low",
    "propagandaIndicators": "None Detected",
    "factConfidence": "High",
    "missingInformation": "Low",
    "sourcesUsed": ["{source or 'Major News Source'}"]
  }}
}}

Guidelines:
- credibilityScore must be an integer between 0 and 100.
- Qualitative ratings (sourceReliability, biasLevel, emotionalLanguage, factConfidence, missingInformation) must be "High", "Medium", or "Low".
- If any specific field is not applicable, return an empty string "" or empty list [].

ARTICLE:
TITLE: {title}
{source_block}{context_block}

Respond with valid JSON only starting with '{{':"""


# ── JSON Parser & Sanitizer ───────────────────────────────────────────────────

def _clean_and_parse_json(raw: str) -> dict:
    """Safely extracts and parses JSON even if wrapped in markdown codeblocks or surrounded by commentary."""
    if not raw or not raw.strip():
        raise ValueError("Empty response received from AI.")

    cleaned = raw.strip()

    # Remove markdown code fences if present
    if cleaned.startswith("```json"):
        cleaned = cleaned[7:]
    elif cleaned.startswith("```"):
        cleaned = cleaned[3:]
    if cleaned.endswith("```"):
        cleaned = cleaned[:-3]
    cleaned = cleaned.strip()

    # Regex search for outermost JSON object
    match = re.search(r"\{.*\}", cleaned, re.DOTALL)
    if match:
        cleaned = match.group(0)

    data = json.loads(cleaned)
    if not isinstance(data, dict):
        raise ValueError(f"Expected JSON object, got {type(data).__name__}")

    # Ensure root sections exist with valid defaults
    if "context" not in data or not isinstance(data["context"], dict):
        data["context"] = {}
    if "impact" not in data or not isinstance(data["impact"], dict):
        data["impact"] = {}
    if "analysis" not in data or not isinstance(data["analysis"], dict):
        data["analysis"] = {}

    return data


# ── Provider: NVIDIA NIM ──────────────────────────────────────────────────────

def _call_nvidia(prompt: str, nvidia_api_key: str, model: str = PRIMARY_NVIDIA_MODEL, language: str = "en") -> str:
    """Call NVIDIA NIM API. Fast, high-throughput editorial inference."""
    from openai import OpenAI

    client = OpenAI(
        base_url="https://integrate.api.nvidia.com/v1",
        api_key=nvidia_api_key,
        timeout=35.0,
    )

    sys_instruction = (
        "You are a precise JSON-generating assistant for Nez News. "
        "You MUST NOT output any internal thoughts, reasoning, or preliminary analysis. "
        "Start your response immediately with the character '{' and end with '}'. "
        "Output valid JSON only."
    )
    if language == "mr":
        sys_instruction = (
            "You are a precise JSON-generating assistant for Nez News. "
            "All text analysis and descriptive content MUST be generated strictly in Marathi (मराठी). "
            "You MUST NOT output any internal thoughts, reasoning, or preliminary analysis. "
            "Start your response immediately with the character '{' and end with '}'. "
            "Output valid JSON only."
        )

    completion = client.chat.completions.create(
        model=model,
        messages=[
            {
                "role": "system",
                "content": sys_instruction,
            },
            {"role": "user", "content": prompt},
        ],
        max_tokens=950 if language == "mr" else 650,
        temperature=0.15,
    )

    content = completion.choices[0].message.content or ""
    return content.strip()


# ── Provider: Groq (Emergency Fallback) ────────────────────────────────────────

def _call_groq(prompt: str, groq_api_key: str, language: str = "en") -> str:
    """Call Groq API as an emergency fallback."""
    from openai import OpenAI

    client = OpenAI(
        base_url="https://api.groq.com/openai/v1",
        api_key=groq_api_key,
        timeout=25.0,
    )

    sys_instruction = (
        "You are a precise JSON-generating assistant for Nez News. "
        "You always return valid JSON only and nothing else."
    )
    if language == "mr":
        sys_instruction = (
            "You are a precise JSON-generating assistant for Nez News. "
            "All text analysis and descriptions must be strictly in Marathi (मराठी). "
            "All JSON keys must remain strictly in English. "
            "You always return valid JSON only and nothing else."
        )

    completion = client.chat.completions.create(
        model=GROQ_MODEL,
        messages=[
            {
                "role": "system",
                "content": sys_instruction,
            },
            {"role": "user", "content": prompt},
        ],
        max_tokens=950 if language == "mr" else 650,
        temperature=0.2,
    )

    content = completion.choices[0].message.content or ""
    return content.strip()


# ── Main generation function ──────────────────────────────────────────────────

def generate_article_analysis(
    title: str,
    overview: Optional[str],
    source: Optional[str],
    nvidia_api_key: str,
    groq_api_key: str = "",
    language: str = "en",
) -> dict:
    """Generate analysis, context, and impact for an article.

    Primary provider: NVIDIA NIM (openai/gpt-oss-20b)
    Secondary provider: NVIDIA NIM (meta/llama-3.2-11b-vision-instruct)
    Emergency fallback: Groq (openai/gpt-oss-20b)

    Returns a dict with keys: ``analysis``, ``context``, ``impact`` (serialized JSON strings).
    Raises RuntimeError on failure.
    """
    prompt = _build_generation_prompt(title, overview, source, language=language)
    data = None
    last_error = None

    # ── 1. Try NVIDIA NIM (Primary: openai/gpt-oss-20b, Secondary: meta/llama-3.2-11b-vision-instruct) ─
    if nvidia_api_key:
        for model_to_try in [PRIMARY_NVIDIA_MODEL, SECONDARY_NVIDIA_MODEL]:
            try:
                logger.info("[ai_processing] Calling NVIDIA NIM (%s, lang=%s)", model_to_try, language)
                raw = _call_nvidia(prompt, nvidia_api_key, model=model_to_try, language=language)
                data = _clean_and_parse_json(raw)
                logger.info("[ai_processing] NVIDIA NIM succeeded with %s", model_to_try)
                break
            except Exception as exc:
                logger.warning("[ai_processing] NVIDIA NIM model %s failed: %s", model_to_try, exc)
                last_error = exc
                data = None

    # ── 2. Fallback: Groq (if NVIDIA NIM failed or key not set) ────────────────
    if not data and groq_api_key:
        try:
            logger.info("[ai_processing] Falling back to Groq emergency backup (%s, lang=%s)", GROQ_MODEL, language)
            raw = _call_groq(prompt, groq_api_key, language=language)
            data = _clean_and_parse_json(raw)
            logger.info("[ai_processing] Groq backup succeeded")
        except Exception as exc:
            logger.error("[ai_processing] Groq fallback failed: %s", exc)
            last_error = exc
            data = None

    if not data:
        err_msg = f"All AI providers failed. Last error: {last_error}" if last_error else "No AI provider key configured."
        logger.error("[ai_processing] %s", err_msg)
        raise RuntimeError(err_msg)

    result = {
        "analysis": json.dumps(data.get("analysis", {})),
        "context":  json.dumps(data.get("context", {})),
        "impact":   json.dumps(data.get("impact", {})),
    }

    # Verify at least one section has non-trivial content
    if result["analysis"] == "{}" and result["context"] == "{}" and result["impact"] == "{}":
        raise ValueError("AI returned completely empty sections.")

    return result

