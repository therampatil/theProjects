import hashlib
import logging
import datetime
from typing import List
from sqlalchemy.orm import Session

from app.models.centralized_content import CentralizedContent
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem
from app.ingestion.ai_processor import ContentAIProcessor
from app.services.notification_trigger_service import NotificationTriggerService

logger = logging.getLogger(__name__)


class IngestionPipeline:
    """
    Unified Ingestion Pipeline:
    Fetch -> Validate -> Normalize -> Deduplicate -> AI Process -> Multi-Widget Mapping -> Store
    """

    def __init__(self, db: Session):
        self.db = db

    def run_fetcher(self, fetcher: BaseFetcher) -> int:
        logger.info(f"Starting ingestion run for source: {fetcher.source_name}")
        try:
            raw_items: List[RawIngestionItem] = fetcher.fetch()
        except Exception as e:
            logger.error(f"Error fetching from {fetcher.source_name}: {e}", exc_info=True)
            return 0

        stored_count = 0
        breaking_candidates = []
        for item in raw_items:
            # 1. Validation & Normalization
            if not item.title or not item.source_name:
                continue

            # 2. Content Hash generation for Deduplication
            hash_base = f"{item.source_name}:{item.original_url or item.title}"
            content_hash = hashlib.sha256(hash_base.encode('utf-8')).hexdigest()

            # 3. Check existing item in DB
            existing = self.db.query(CentralizedContent).filter(
                CentralizedContent.content_hash == content_hash
            ).first()

            now = datetime.datetime.utcnow()

            if existing:
                # Update existing record structured_data and fetched_at timestamp
                existing.structured_data = item.structured_data or existing.structured_data
                existing.fetched_at = now
                if item.summary:
                    existing.summary = item.summary
                self.db.commit()
                continue

            # 4. AI Enrichment
            ai_meta = ContentAIProcessor.process(item)

            # 5. Determine Widget Types mapping
            widget_types = list(set(item.widget_types + fetcher.default_widget_types))

            # 6. Create Centralized Content entry
            new_record = CentralizedContent(
                content_hash=content_hash,
                source_name=item.source_name,
                title=item.title.strip(),
                summary=ai_meta.get("summary") or item.summary or "",
                raw_content=item.raw_content,
                original_url=item.original_url,
                widget_types=widget_types,
                categories=item.categories,
                tags=item.tags,
                ai_metadata=ai_meta,
                structured_data=item.structured_data,
                language="en",
                published_at=item.published_at or now,
                fetched_at=now,
            )

            self.db.add(new_record)
            self.db.flush() # get new_record.id without full commit
            
            # Collect breaking news candidate (batched outside loop to prevent multi-notification bursts)
            if "topHeadlines" in widget_types:
                breaking_candidates.append(new_record)

            stored_count += 1

        self.db.commit()
        logger.info(f"Completed ingestion for {fetcher.source_name}: {stored_count} new items stored.")

        # 7. Trigger at most ONE breaking news notification per ingestion batch
        if breaking_candidates:
            NotificationTriggerService.trigger_breaking_news(self.db, breaking_candidates[0])

        return stored_count
