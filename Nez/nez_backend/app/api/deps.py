from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.core.database import SessionLocal, NewsSessionLocal
from firebase_admin import auth
from app.models.user import User

# Reusable HTTP Bearer scheme — auto-documents the lock icon in Swagger
bearer_scheme = HTTPBearer()


def get_db():
    """Dependency that provides a user-database session per request."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_news_db():
    """Dependency that provides a news-database session per request (read-only)."""
    db = NewsSessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    """Decode the Bearer JWT and return the authenticated User row.

    Raises:
        401: If the token is missing, malformed, expired, or the user no longer exists.
    """
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials.",
        headers={"WWW-Authenticate": "Bearer"},
    )

    try:
        decoded_token = auth.verify_id_token(credentials.credentials)
        email = decoded_token.get("email")
    except Exception as e:
        import logging
        logging.getLogger(__name__).warning(f"Firebase token verification failed: {e}")
        raise credentials_exception

    if email is None:
        raise credentials_exception

    user = db.query(User).filter(User.email == email).first()
    if user is None:
        raise credentials_exception

    return user
