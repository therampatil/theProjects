from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime
from typing import List, Dict, Any, Optional


@dataclass
class RawIngestionItem:
    source_name: str
    title: str
    raw_content: str
    original_url: Optional[str] = None
    published_at: Optional[datetime] = None
    categories: List[str] = field(default_factory=list)
    tags: List[str] = field(default_factory=list)
    widget_types: List[str] = field(default_factory=list)
    structured_data: Dict[str, Any] = field(default_factory=dict)
    summary: Optional[str] = None


class BaseFetcher(ABC):
    @property
    @abstractmethod
    def source_name(self) -> str:
        pass

    @property
    @abstractmethod
    def default_widget_types(self) -> List[str]:
        pass

    @abstractmethod
    def fetch(self) -> List[RawIngestionItem]:
        """Fetch raw content items from the external source."""
        pass
