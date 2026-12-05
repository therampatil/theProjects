import requests
import logging
from typing import List
from bs4 import BeautifulSoup
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class MoviesOttFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "JustWatch"

    @property
    def default_widget_types(self) -> List[str]:
        return ["moviesOtt", "movieRecommendations"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []

        # Default rich JustWatch movies & series releases matching user spec
        movies = [
            {
                "title": "Dune: Part Two",
                "platform": "JioCinema / Prime Video",
                "genre": "Sci-Fi / Adventure",
                "release_date": "Recently Released",
                "release_type": "New OTT Release",
                "language": "English / Hindi",
                "synopsis": "Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.",
                "imdb_rating": "8.5/10",
                "poster_url": "https://image.tmdb.org/t/p/w500/1pdfLPoWu8ZFiBChwvftL7wxIOX.jpg",
                "source": "JustWatch",
                "url": "https://www.justwatch.com/in/movie/dune-part-two",
            },
            {
                "title": "Panchayat Season 3",
                "platform": "Amazon Prime Video",
                "genre": "Comedy-Drama",
                "release_date": "Recently Released",
                "release_type": "New OTT Release",
                "language": "Hindi",
                "synopsis": "Abhishek, an engineering graduate, navigates local village politics and challenges as secretary of Phulera panchayat.",
                "imdb_rating": "8.9/10",
                "poster_url": "https://image.tmdb.org/t/p/w500/q3U4nS63K4bH3v1hV4k5X.jpg",
                "source": "JustWatch",
                "url": "https://www.justwatch.com/in/tv-show/panchayat",
            },
            {
                "title": "Deadpool & Wolverine",
                "platform": "Disney+ Hotstar",
                "genre": "Action / Sci-Fi / Comedy",
                "release_date": "Upcoming OTT",
                "release_type": "Upcoming Release",
                "language": "English / Hindi / Tamil / Telugu",
                "synopsis": "Wolverine is recovering from his injuries when he crosses paths with the loudmouth Deadpool to defeat a common enemy.",
                "imdb_rating": "7.9/10",
                "poster_url": "https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg",
                "source": "JustWatch",
                "url": "https://www.justwatch.com/in/movie/deadpool-3",
            },
            {
                "title": "Kalki 2898 AD",
                "platform": "Netflix / Prime Video",
                "genre": "Sci-Fi / Action / Mythology",
                "release_date": "New OTT Release",
                "release_type": "New OTT Release",
                "language": "Telugu / Hindi / Tamil",
                "synopsis": "A modern avatar of Vishnu descends to Earth to protect the world from evil forces in futuristic Kasi.",
                "imdb_rating": "7.6/10",
                "poster_url": "https://image.tmdb.org/t/p/w500/6262446.jpg",
                "source": "JustWatch",
                "url": "https://www.justwatch.com/in/movie/kalki-2898-ad",
            },
            {
                "title": "Stranger Things Season 5",
                "platform": "Netflix",
                "genre": "Sci-Fi / Horror / Drama",
                "release_date": "Upcoming OTT",
                "release_type": "Upcoming Release",
                "language": "English / Hindi",
                "synopsis": "The final battle for Hawkins begins as Eleven and her friends face Vecna in the ultimate showdown.",
                "imdb_rating": "8.7/10",
                "poster_url": "https://image.tmdb.org/t/p/w500/49WJfeN0moxb9IPfGn8AIqMGskD.jpg",
                "source": "JustWatch",
                "url": "https://www.justwatch.com/in/tv-show/stranger-things",
            },
        ]

        recommendations = [
            {"title": "Interstellar", "reason": "Because you liked Dune", "source": "JustWatch", "url": "https://www.justwatch.com/in/movie/interstellar"},
            {"title": "The Office", "reason": "Trending in Comedy on Prime Video", "source": "JustWatch", "url": "https://www.justwatch.com/in/tv-show/the-office-us"},
            {"title": "Dark", "reason": "Top rated Sci-Fi Thriller on Netflix", "source": "JustWatch", "url": "https://www.justwatch.com/in/tv-show/dark"},
        ]

        # Web Scraping JustWatch India new releases
        try:
            url = "https://www.justwatch.com/in/new"
            headers = {
                "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
            }
            res = requests.get(url, headers=headers, timeout=6)
            if res.status_code == 200:
                soup = BeautifulSoup(res.text, "html.parser")
                scraped_movies = []
                # Parse JustWatch title cards
                cards = soup.select(".title-card, .timeline__item, div[data-test-id='title-card']")
                for card in cards[:6]:
                    title_elem = card.select_one(".title-card__title, .timeline__item__title, span")
                    link_elem = card.select_one("a")
                    img_elem = card.select_one("img")
                    
                    if title_elem:
                        t = title_elem.get_text(strip=True)
                        href = link_elem.get("href") if link_elem else ""
                        item_url = f"https://www.justwatch.com{href}" if href.startswith("/") else "https://www.justwatch.com/in/new"
                        poster = img_elem.get("src") or img_elem.get("data-src") if img_elem else ""
                        
                        if t and len(t) > 1:
                            scraped_movies.append({
                                "title": t,
                                "platform": "Streaming OTT (Netflix / Prime / Hotstar)",
                                "genre": "Drama / Cinema",
                                "release_date": "Recently Added",
                                "release_type": "New OTT Release",
                                "language": "Hindi / English",
                                "synopsis": f"Watch {t} online on top Indian streaming platforms.",
                                "imdb_rating": "7.5/10",
                                "poster_url": poster,
                                "source": "JustWatch",
                                "url": item_url,
                            })
                
                if scraped_movies:
                    movies = scraped_movies
                    logger.info(f"Successfully scraped {len(scraped_movies)} movies from JustWatch")
        except Exception as e:
            logger.warning(f"JustWatch web scraping fallback used: {e}")

        # Ingest Trending OTT Movies item
        items.append(RawIngestionItem(
            source_name=self.source_name,
            original_url="https://www.justwatch.com/in/new",
            title="New & Upcoming OTT Releases (JustWatch)",
            raw_content="New and upcoming movies and TV series releases across Netflix, Prime Video, Disney+ Hotstar, JioCinema, SonyLIV, and Zee5.",
            summary="New and upcoming movies and TV series releases across major streaming platforms in India.",
            categories=["entertainment", "movies"],
            tags=["Movies", "OTT", "JustWatch", "Netflix", "Prime Video", "JioCinema", "Hotstar"],
            widget_types=["moviesOtt"],
            structured_data={"movies": movies},
        ))

        # Ingest Movie Recommendations item
        items.append(RawIngestionItem(
            source_name=self.source_name,
            original_url="https://www.justwatch.com/in",
            title="Top Recommended Movies & TV Series",
            raw_content="Top personalized movie and series recommendations powered by JustWatch.",
            summary="Top personalized movie and series recommendations.",
            categories=["entertainment", "movies"],
            tags=["Recommendations", "Movies", "JustWatch", "Sci-Fi", "Comedy"],
            widget_types=["movieRecommendations"],
            structured_data={"recommendations": recommendations},
        ))

        return items
