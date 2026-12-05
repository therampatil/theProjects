import logging
import requests
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)

class JobsFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Remotive Jobs"

    @property
    def default_widget_types(self) -> List[str]:
        return ["jobAlerts", "jobs"]

    def fetch(self) -> List[RawIngestionItem]:
        jobs_list = []
        try:
            # Fetch live jobs from Remotive API (no auth required)
            response = requests.get("https://remotive.com/api/remote-jobs?limit=5", timeout=10)
            response.raise_for_status()
            data = response.json()
            jobs = data.get("jobs", [])
            
            for job in jobs[:3]:
                # Map to frontend format
                salary = job.get("salary")
                jobs_list.append({
                    "role": job.get("title", "--"),
                    "company": job.get("company_name", "--"),
                    "location": job.get("candidate_required_location", "Remote"),
                    "salary": salary if salary else "Competitive",
                    "url": job.get("url", "https://remotive.com/")
                })
        except Exception as e:
            logger.error(f"Failed to fetch jobs from Remotive: {e}")
            
        # Fallback if API fails or returns no jobs
        if not jobs_list:
            jobs_list = [
                {"role": "Senior AI Engineer", "company": "Google India", "location": "Bengaluru / Remote", "salary": "₹35 - 50 LPA", "url": "https://careers.google.com/"},
                {"role": "Product Designer", "company": "Swiggy", "location": "Bengaluru", "salary": "₹24 - 32 LPA", "url": "https://careers.swiggy.com/"},
                {"role": "Backend Engineer (Python/FastAPI)", "company": "Nez", "location": "Remote", "salary": "₹28 - 40 LPA", "url": "https://linkedin.com/"},
            ]

        items = []
        items.append(RawIngestionItem(
            source_name=self.source_name,
            title="Tech Hiring & Career Alerts",
            raw_content="Top engineering and tech job openings from across the globe.",
            summary="Top remote engineering and tech job openings.",
            categories=["career", "jobs"],
            tags=["Jobs", "Remotive", "Hiring", "Engineering", "Careers"],
            widget_types=["jobAlerts", "jobs"],
            structured_data={"jobs": jobs_list},
        ))

        return items
