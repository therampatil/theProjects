import time
from typing import List, Dict, Any
from sqlalchemy.orm import Session
from app.models.user import User
from app.models.user_dashboard_widget import UserDashboardWidget
from app.schemas.daily_widget_schema import DashboardWidgetSchema, UserDashboardResponse, WidgetCategoryCatalogResponse, WidgetMetaSchema

# Persona Templates Catalog
TEMPLATES_MAP = {
    "general_reader": [
        ("weather", "Weather & AQI"),
        ("quote", "Daily Quote & Spark"),
        ("topHeadlines", "Top AI Headlines"),
        ("sportsCricket", "Cricket & Live Scores"),
        ("learnToday", "Learn Today / Science"),
    ],
    "student_aspirant": [
        ("quote", "Daily Quote & Spark"),
        ("currentAffairs", "Current Affairs Daily"),
        ("learnToday", "Learn Today / Science"),
        ("topHeadlines", "Top AI Headlines"),
        ("jobAlerts", "Jobs & Hiring Alerts"),
    ],
    "software_engineer": [
        ("topHeadlines", "Top AI Headlines"),
        ("startups", "Startups & Funding"),
        ("jobAlerts", "Jobs & Hiring Alerts"),
        ("learnToday", "Learn Today / Science"),
        ("weather", "Weather & AQI"),
    ],
    "investor_trader": [
        ("stockMarket", "Stock Market Tickers"),
        ("topHeadlines", "Top AI Headlines"),
        ("startups", "Startups & Funding"),
        ("weather", "Weather & AQI"),
    ],
    "startup_founder": [
        ("startups", "Startups & Funding"),
        ("topHeadlines", "Top AI Headlines"),
        ("stockMarket", "Stock Market Tickers"),
        ("quote", "Daily Quote & Spark"),
    ],
}


def get_user_dashboard(user: User, db: Session) -> UserDashboardResponse:
    db_widgets = (
        db.query(UserDashboardWidget)
        .filter(UserDashboardWidget.user_id == user.id)
        .order_by(UserDashboardWidget.order.asc())
        .all()
    )

    if not db_widgets:
        # Seed default General Reader template
        db_widgets = apply_dashboard_template(user=user, template_id="general_reader", db=db)

    items = [
        DashboardWidgetSchema(
            id=w.widget_id,
            type=w.type,
            title=w.title,
            isEnabled=w.is_enabled,
            order=w.order,
            settings=w.settings or {},
        )
        for w in db_widgets
    ]

    return UserDashboardResponse(
        widgets=items,
        total_count=len(items),
    )


def sync_user_dashboard(user: User, widgets: List[DashboardWidgetSchema], db: Session) -> UserDashboardResponse:
    # Delete existing layout for user
    db.query(UserDashboardWidget).filter(UserDashboardWidget.user_id == user.id).delete()

    db_items = []
    for idx, w in enumerate(widgets):
        item = UserDashboardWidget(
            user_id=user.id,
            widget_id=w.id,
            type=w.type,
            title=w.title,
            is_enabled=w.isEnabled,
            order=idx,
            settings=w.settings,
        )
        db.add(item)
        db_items.append(item)

    db.commit()

    return get_user_dashboard(user=user, db=db)


def apply_dashboard_template(user: User, template_id: str, db: Session) -> List[UserDashboardWidget]:
    template_widgets = TEMPLATES_MAP.get(template_id, TEMPLATES_MAP["general_reader"])

    db.query(UserDashboardWidget).filter(UserDashboardWidget.user_id == user.id).delete()

    created_items = []
    now_ms = int(time.time() * 1000)
    for idx, (type_name, title) in enumerate(template_widgets):
        w = UserDashboardWidget(
            user_id=user.id,
            widget_id=f"widget_{type_name}_{idx}_{now_ms}",
            type=type_name,
            title=title,
            is_enabled=True,
            order=idx,
            settings={},
        )
        db.add(w)
        created_items.append(w)

    db.commit()
    return created_items
