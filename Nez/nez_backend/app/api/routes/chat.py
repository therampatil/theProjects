"""AI Chat endpoint — article-aware news chatbot.

POST /chat/{article_id}
    body: { "message": "...", "history": [{"role":"user"|"assistant","content":"..."}] }
    response: { "reply": "..." }

The assistant is constrained to the article context via the system prompt.
Uses NVIDIA NIM (nvidia/nemotron-3-super-120b-a12b) for fast, free inference.
"""

import logging
from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.api.deps import get_current_user, get_db
from app.core.config import settings
from app.models.user import User
from app.models.news_article import NewsArticle
from app.core.database import NewsSessionLocal

logger = logging.getLogger(__name__)
router = APIRouter()

# ── Pydantic schemas ──────────────────────────────────────────────────────────

class ChatMessage(BaseModel):
    role: str       # "user" or "assistant"
    content: str


class ChatRequest(BaseModel):
    message: str
    history: List[ChatMessage] = []
    title: Optional[str] = None


class ChatResponse(BaseModel):
    reply: str


# ── System prompt builder ─────────────────────────────────────────────────────

def _build_system_prompt(article: Optional[NewsArticle]) -> str:
    if article is None:
        return (
            "You are Nez AI, a helpful news assistant. "
            "Answer questions about current events clearly and concisely."
        )

    parts = [f'ARTICLE TITLE: {article.title}']
    if article.overview:
        parts.append(f'WHAT HAPPENED:\n{article.overview}')
    if article.analysis:
        parts.append(f'ANALYSIS:\n{article.analysis}')
    if article.context:
        parts.append(f'CONTEXT:\n{article.context}')
    if article.impact:
        parts.append(f'IMPACT:\n{article.impact}')
    if article.category:
        parts.append(f'CATEGORY: {article.category}')
    if article.source:
        parts.append(f'SOURCE: {article.source}')

    article_context = '\n\n'.join(parts)

    return f"""You are Nez AI, an expert journalistic assistant embedded in the Nez news app.

The user is reading the following article and wants to discuss it:

---
{article_context}
---

STRICT INSTRUCTIONS:
1. YOU MUST ONLY ANSWER QUESTIONS RELATED TO THIS SPECIFIC ARTICLE. 
2. If the user asks a question that is NOT related to the article context above, you MUST politely refuse to answer and redirect them back to the article's topic. Do not answer general knowledge questions outside the scope of the article.
3. Keep responses highly concise, insightful, and easily scannable (2-4 sentences for most queries).
4. Provide deeper context or analysis *only* if it directly enhances the understanding of this specific article.
5. Do not hallucinate or make up facts. If the article does not contain the answer, and it is not factual background knowledge directly relevant to the article, state that the article does not provide that information.
6. Maintain an objective, neutral, and journalistic tone at all times.
"""


# ── Chat endpoint ─────────────────────────────────────────────────────────────

@router.post("/{article_id}", response_model=ChatResponse)
def chat_about_article(
    article_id: int,
    body: ChatRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Chat with the AI about a specific news article.

    The AI is primed with the article's title, overview, why-it-matters, and impact.
    Conversation history is passed by the client for multi-turn support.
    """
    if not settings.NVIDIA_API_KEY:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="AI chat is not configured. Please set NVIDIA_API_KEY.",
        )

    # Fetch article context from news DB
    news_db = NewsSessionLocal()
    article = None
    try:
        from app.models.maharashtra_article import MaharashtraArticle
        from app.models.maharashtra_headline import MaharashtraHeadline
        from app.models.headline import NewsHeadline

        if body.title:
            # First try matching by title to ensure correctness
            article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.title == body.title).first()
            if not article:
                article = news_db.query(NewsArticle).filter(NewsArticle.title == body.title).first()
            
        if not article:
            # Check by article_id across tables
            article = news_db.query(NewsArticle).filter(NewsArticle.id == article_id).first()
            if not article:
                article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.id == article_id).first()
            
            if not article:
                mh_headline = news_db.query(MaharashtraHeadline).filter(MaharashtraHeadline.id == article_id).first()
                if mh_headline:
                    article = news_db.query(MaharashtraArticle).filter(MaharashtraArticle.url == mh_headline.article_url).first()
                    if not article:
                        article = mh_headline

            if not article:
                headline = news_db.query(NewsHeadline).filter(NewsHeadline.id == article_id).first()
                if headline:
                    article = news_db.query(NewsArticle).filter(NewsArticle.url == headline.article_url).first()
                    if not article:
                        article = news_db.query(NewsArticle).filter(NewsArticle.title == headline.headline).first()
    finally:
        news_db.close()

    system_prompt = _build_system_prompt(article)

    # Build message list for NVIDIA
    messages = [{"role": "system", "content": system_prompt}]
    for msg in body.history[-10:]:   # cap at last 10 turns to stay within context
        messages.append({"role": msg.role, "content": msg.content})
    messages.append({"role": "user", "content": body.message})

    # Call NVIDIA NIM
    try:
        from openai import OpenAI  # imported lazily so boot doesn't fail without key
        client = OpenAI(
            base_url="https://integrate.api.nvidia.com/v1",
            api_key=settings.NVIDIA_API_KEY
        )
        try:
            completion = client.chat.completions.create(
                model="openai/gpt-oss-20b",
                messages=messages,
                max_tokens=512,
                temperature=0.6,
            )
        except Exception as primary_exc:
            logger.warning("[chat] Primary model failed (%s), falling back to meta/llama-3.2-11b-vision-instruct", primary_exc)
            completion = client.chat.completions.create(
                model="meta/llama-3.2-11b-vision-instruct",
                messages=messages,
                max_tokens=512,
                temperature=0.6,
            )
        reply = completion.choices[0].message.content or ""
    except Exception as exc:
        logger.error("[chat] NVIDIA error: %s", exc)
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="AI service is temporarily unavailable. Please try again.",
        )

    return ChatResponse(reply=reply.strip())
