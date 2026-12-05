from fastapi import APIRouter, Depends, BackgroundTasks
from sqlalchemy.orm import Session
from app.api.deps import get_db
from app.models.centralized_content import CentralizedContent
from app.ingestion.scheduler import run_all_ingestion_now

router = APIRouter()


@router.post("/trigger-all")
def trigger_full_ingestion(background_tasks: BackgroundTasks):
    """
    Manually trigger full content ingestion pipeline across all registered sources.
    """
    background_tasks.add_task(run_all_ingestion_now)
    return {"message": "Ingestion pipeline triggered in background"}


@router.get("/status")
def get_ingestion_status(db: Session = Depends(get_db)):
    """
    Check the total stored content items in CentralizedContent database table.
    """
    total_count = db.query(CentralizedContent).count()
    recent_items = (
        db.query(CentralizedContent)
        .order_by(CentralizedContent.fetched_at.desc())
        .limit(10)
        .all()
    )

    return {
        "total_items": total_count,
        "recent_items": [
            {
                "id": item.id,
                "title": item.title,
                "source": item.source_name,
                "widget_types": item.widget_types,
                "fetched_at": item.fetched_at.isoformat() if item.fetched_at else None,
            }
            for item in recent_items
        ],
    }
