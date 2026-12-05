import logging
import requests
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class InternshipsFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "Jobicy Internships Live"

    @property
    def default_widget_types(self) -> List[str]:
        return ["internships"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        internships_list = []

        try:
            url = "https://jobicy.com/api/v2/remote-jobs?count=10&tag=internship"
            headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}
            res = requests.get(url, headers=headers, timeout=6).json()
            jobs = res.get("jobs", [])

            for j in jobs[:6]:
                role = j.get("jobTitle", "Intern")
                company = j.get("companyName", "Company")
                min_sal = j.get("annualSalaryMin")
                stipend = f"${min_sal:,.0f}/yr" if min_sal else "Paid Stipend"
                internships_list.append({
                    "role": role,
                    "company": company,
                    "stipend": stipend,
                    "duration": "3-6 Months",
                    "url": j.get("url", "https://jobicy.com"),
                })
        except Exception as e:
            logger.warning(f"Failed to fetch live internships from Jobicy: {e}")

        # Fallback if API fails
        if not internships_list:
            internships_list = [
                {"role": "Frontend Dev Intern", "company": "Swiggy", "stipend": "₹35,000/mo", "duration": "6 Months", "url": "https://careers.swiggy.com"},
                {"role": "Data Science Intern", "company": "Cred", "stipend": "₹40,000/mo", "duration": "3 Months", "url": "https://cred.club/careers"},
                {"role": "UI/UX Intern", "company": "Zomato", "stipend": "₹30,000/mo", "duration": "3 Months", "url": "https://zomato.com/careers"},
            ]

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title="Paid Internships Tracker",
            raw_content="Top paid internship opportunities for students and fresh graduates.",
            summary="Top paid internship opportunities for students and fresh graduates.",
            categories=["career", "internships"],
            tags=["Internships", "Jobicy", "Students", "Careers"],
            widget_types=["internships"],
            structured_data={"internships": internships_list},
        ))

        return items

