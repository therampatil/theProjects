from typing import List, Dict, Any, Optional
from pydantic import BaseModel, Field


class DashboardWidgetSchema(BaseModel):
    id: str = Field(..., description="Unique widget instance identifier")
    type: str = Field(..., description="Widget type identifier")
    title: str = Field(..., description="Customizable display title")
    isEnabled: bool = Field(True, description="Whether the widget is active")
    order: int = Field(0, description="Display order index")
    settings: Dict[str, Any] = Field(default_factory=dict, description="Custom widget settings")


class UserDashboardResponse(BaseModel):
    widgets: List[DashboardWidgetSchema]
    total_count: int
    active_template: Optional[str] = None


class UpdateDashboardLayoutPayload(BaseModel):
    widgets: List[DashboardWidgetSchema]


class WidgetMetaSchema(BaseModel):
    type: str
    title: str
    description: str
    icon: str
    category: str


class WidgetCategoryCatalogResponse(BaseModel):
    categories: List[str]
    widgets: List[WidgetMetaSchema]
