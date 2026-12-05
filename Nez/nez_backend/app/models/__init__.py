# Import all models for Base.metadata
from app.models.user import User
from app.models.interaction import Interaction
from app.models.bookmark import Bookmark
from app.models.user_preference import UserPreference
from app.models.followed_story import FollowedStory
from app.models.notification import Notification, FCMToken
from app.models.debate_vote import DebateVote
from app.models.user_dashboard_widget import UserDashboardWidget
from app.models.centralized_content import CentralizedContent
from app.models.news_article import NewsArticle
from app.models.maharashtra_article import MaharashtraArticle
from app.models.maharashtra_headline import MaharashtraHeadline

__all__ = [
    "User",
    "Interaction",
    "Bookmark",
    "UserPreference",
    "FollowedStory",
    "Notification",
    "FCMToken",
    "DebateVote",
    "UserDashboardWidget",
    "CentralizedContent",
    "NewsArticle",
    "MaharashtraArticle",
    "MaharashtraHeadline",
]

