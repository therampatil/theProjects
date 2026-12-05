"""
image_extractor.py
------------------
Image extraction utilities for the News Curation Agent.

Extracts featured/header images from news articles using multiple strategies:
1. RSS feed image tags (media:content, enclosure, media:thumbnail)
2. Open Graph meta tags (og:image)
3. Twitter Card meta tags (twitter:image)
4. Schema.org metadata
5. Common article image selectors (fallback)

Returns the first valid image URL found, or None if no image is available.
"""

from __future__ import annotations

import logging
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

REQUEST_TIMEOUT: int = 10

USER_AGENT: str = "Mozilla/5.0 (compatible; NewsCuratorBot/1.0)"

# Minimum dimensions for a valid article image (filters out icons/logos)
MIN_IMAGE_WIDTH: int = 200
MIN_IMAGE_HEIGHT: int = 200

# ---------------------------------------------------------------------------
# RSS Feed Image Extraction
# ---------------------------------------------------------------------------


def extract_image_from_rss_entry(entry: dict) -> str | None:
    """
    Extract image URL from RSS/Atom feed entry.
    
    Checks multiple possible fields in order of preference:
    1. media:content (most common in news RSS feeds)
    2. media:thumbnail
    3. enclosure (podcast-style image tags)
    4. content HTML (parse for img tags)
    
    Parameters
    ----------
    entry : dict
        A feedparser entry dict from an RSS/Atom feed.
    
    Returns
    -------
    str | None
        Image URL if found, None otherwise.
    """
    # Try media:content (most news sites use this)
    media_content = entry.get("media_content", [])
    if media_content:
        for media in media_content:
            if isinstance(media, dict):
                url = media.get("url", "")
                media_type = media.get("type", "")
                if url and ("image" in media_type or _looks_like_image_url(url)):
                    logger.debug("  [ImageExtractor] Found media:content image: %s", url)
                    return url.strip()
    
    # Try media:thumbnail
    media_thumbnail = entry.get("media_thumbnail", [])
    if media_thumbnail:
        for thumb in media_thumbnail:
            if isinstance(thumb, dict):
                url = thumb.get("url", "")
                if url:
                    logger.debug("  [ImageExtractor] Found media:thumbnail image: %s", url)
                    return url.strip()
    
    # Try enclosure
    enclosures = entry.get("enclosures", [])
    for enc in enclosures:
        if isinstance(enc, dict):
            url = enc.get("href") or enc.get("url", "")
            enc_type = enc.get("type", "")
            if url and ("image" in enc_type or _looks_like_image_url(url)):
                logger.debug("  [ImageExtractor] Found enclosure image: %s", url)
                return url.strip()
    
    # Try parsing summary/content HTML for img tags
    summary = entry.get("summary", "") or entry.get("description", "")
    if summary:
        try:
            soup = BeautifulSoup(summary, "html.parser")
            img = soup.find("img")
            if img and img.get("src"):
                url = img["src"]
                logger.debug("  [ImageExtractor] Found summary img tag: %s", url)
                return url.strip()
        except Exception:
            pass
    
    # Try content array (some feeds store images here)
    content = entry.get("content", [])
    if content:
        for item in content:
            if isinstance(item, dict):
                value = item.get("value", "")
                if value:
                    try:
                        soup = BeautifulSoup(value, "html.parser")
                        img = soup.find("img")
                        if img and img.get("src"):
                            url = img["src"]
                            logger.debug("  [ImageExtractor] Found content img tag: %s", url)
                            return url.strip()
                    except Exception:
                        pass
    
    return None


# ---------------------------------------------------------------------------
# HTML/Web Page Image Extraction
# ---------------------------------------------------------------------------


def extract_image_from_url(url: str) -> str | None:
    """
    Fetch the article page and extract the featured/header image.
    
    Uses multiple strategies in order of reliability:
    1. Open Graph og:image meta tag
    2. Twitter Card twitter:image meta tag
    3. Schema.org image metadata
    4. First large <img> in article content area
    
    Parameters
    ----------
    url : str
        Full URL of the article page.
    
    Returns
    -------
    str | None
        Image URL if found, None otherwise.
    """
    if not url:
        return None
    
    try:
        response = requests.get(
            url,
            timeout=REQUEST_TIMEOUT,
            headers={"User-Agent": USER_AGENT}
        )
        response.raise_for_status()
        soup = BeautifulSoup(response.text, "html.parser")
    except Exception as exc:
        logger.debug("  [ImageExtractor] Failed to fetch %s — Error: %s", url, exc)
        return None
    
    # Strategy 1: Open Graph og:image (most reliable)
    og_image = soup.find("meta", property="og:image")
    if og_image and og_image.get("content"):
        img_url = _make_absolute_url(og_image["content"], url)
        logger.debug("  [ImageExtractor] Found og:image: %s", img_url)
        return img_url
    
    # Strategy 2: Twitter Card twitter:image
    twitter_image = soup.find("meta", attrs={"name": "twitter:image"})
    if twitter_image and twitter_image.get("content"):
        img_url = _make_absolute_url(twitter_image["content"], url)
        logger.debug("  [ImageExtractor] Found twitter:image: %s", img_url)
        return img_url
    
    # Strategy 3: Schema.org metadata
    schema_img = soup.find("meta", attrs={"itemprop": "image"})
    if schema_img and schema_img.get("content"):
        img_url = _make_absolute_url(schema_img["content"], url)
        logger.debug("  [ImageExtractor] Found schema.org image: %s", img_url)
        return img_url
    
    # Strategy 4: First article/figure img tag (fallback)
    # Look for images inside common article containers
    article_containers = soup.find_all(
        ["article", "figure", "div"],
        class_=lambda c: c and any(
            keyword in c.lower() 
            for keyword in ["article", "content", "story", "featured", "hero", "main-image"]
        ),
        limit=5
    )
    
    for container in article_containers:
        img = container.find("img")
        if img and img.get("src"):
            src = img.get("src", "")
            # Filter out small icons/logos
            width = _parse_dimension(img.get("width", ""))
            height = _parse_dimension(img.get("height", ""))
            
            if (width and height and 
                width >= MIN_IMAGE_WIDTH and 
                height >= MIN_IMAGE_HEIGHT) or (not width and not height):
                img_url = _make_absolute_url(src, url)
                logger.debug("  [ImageExtractor] Found article img: %s", img_url)
                return img_url
    
    # Last resort: first reasonable-looking img on the page
    for img in soup.find_all("img", limit=10):
        src = img.get("src", "")
        if not src:
            continue
        
        # Skip obvious icons/logos/ads
        if any(skip in src.lower() for skip in ["logo", "icon", "ad", "banner", "tracking", "pixel"]):
            continue
        
        img_url = _make_absolute_url(src, url)
        if _looks_like_image_url(img_url):
            logger.debug("  [ImageExtractor] Found fallback img: %s", img_url)
            return img_url
    
    logger.debug("  [ImageExtractor] No image found for %s", url)
    return None

def extract_metadata_from_url(url: str) -> dict[str, str]:
    """
    Fetch the article page and extract both the featured image and publication date.
    
    Returns
    -------
    dict[str, str]
        {"image_url": "...", "published_at": "..."}
    """
    result = {"image_url": "", "published_at": ""}
    if not url:
        return result
    
    try:
        response = requests.get(
            url,
            timeout=REQUEST_TIMEOUT,
            headers={"User-Agent": USER_AGENT}
        )
        response.raise_for_status()
        soup = BeautifulSoup(response.text, "html.parser")
    except Exception as exc:
        logger.debug("  [ImageExtractor/Metadata] Failed to fetch %s — Error: %s", url, exc)
        return result
    
    # 1. Extract Image
    img_url = None
    og_image = soup.find("meta", property="og:image")
    if og_image and og_image.get("content"):
        img_url = _make_absolute_url(og_image["content"], url)
    elif twitter_image := soup.find("meta", attrs={"name": "twitter:image"}):
        if twitter_image.get("content"):
            img_url = _make_absolute_url(twitter_image["content"], url)
    
    if img_url:
        result["image_url"] = img_url

    # 2. Extract Published Date
    pub_date = None
    # Check article:published_time
    if meta_pub := soup.find("meta", property="article:published_time"):
        pub_date = meta_pub.get("content")
    # Check datePublished
    elif meta_date := soup.find("meta", itemprop="datePublished"):
        pub_date = meta_date.get("content")
    # Check pubdate meta
    elif meta_pubdate := soup.find("meta", attrs={"name": "pubdate"}):
        pub_date = meta_pubdate.get("content")
    # Check time tag
    elif time_tag := soup.find("time", attrs={"datetime": True}):
        pub_date = time_tag.get("datetime")
        
    if pub_date:
        result["published_at"] = pub_date.strip()
        
    return result

# ---------------------------------------------------------------------------
# Helper Functions
# ---------------------------------------------------------------------------


def _make_absolute_url(image_url: str, base_url: str) -> str:
    """Convert relative image URLs to absolute URLs."""
    if not image_url:
        return ""
    
    # Already absolute
    if image_url.startswith("http://") or image_url.startswith("https://"):
        return image_url.strip()
    
    # Protocol-relative URL (//example.com/image.jpg)
    if image_url.startswith("//"):
        parsed_base = urlparse(base_url)
        return f"{parsed_base.scheme}:{image_url}".strip()
    
    # Relative URL - join with base
    return urljoin(base_url, image_url).strip()


def _looks_like_image_url(url: str) -> bool:
    """Check if URL looks like an image based on extension."""
    if not url:
        return False
    
    url_lower = url.lower()
    image_extensions = [".jpg", ".jpeg", ".png", ".webp", ".gif", ".svg"]
    return any(url_lower.endswith(ext) for ext in image_extensions)


def _parse_dimension(value: str | int) -> int | None:
    """Parse width/height attribute value to integer."""
    if isinstance(value, int):
        return value
    
    if not value:
        return None
    
    try:
        # Remove 'px' or other units and convert to int
        return int(str(value).rstrip("px% "))
    except (ValueError, AttributeError):
        return None
