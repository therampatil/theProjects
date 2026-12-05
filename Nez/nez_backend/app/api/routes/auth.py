from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from firebase_admin import auth as firebase_auth

from app.core.database import SessionLocal
from app.models.user import User

router = APIRouter()
bearer_scheme = HTTPBearer()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@router.post("/sync", status_code=status.HTTP_200_OK)
def sync_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
):
    """
    Syncs a Firebase user to the PostgreSQL database.
    Called by the app immediately after signing in or signing up with Firebase.
    """
    try:
        decoded_token = firebase_auth.verify_id_token(credentials.credentials)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid Firebase token: {e}"
        )

    email = decoded_token.get("email")
    if not email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Firebase token does not contain an email address."
        )

    # Note: Firebase decoded_token contains 'email_verified' boolean.
    is_email_verified = decoded_token.get("email_verified", False)
    uid = decoded_token.get("uid")
    name = decoded_token.get("name", "")
    
    # Try to find the user
    user = db.query(User).filter(User.email == email).first()
    
    if not user:
        # Create user
        user = User(
            email=email,
            username=name or email.split("@")[0],
            auth_provider="firebase",
            provider_id=uid,
            is_email_verified=is_email_verified,
        )
        db.add(user)
    else:
        # Update user's verification status if needed
        if is_email_verified and not user.is_email_verified:
            user.is_email_verified = True
            db.add(user)
            
    db.commit()
    db.refresh(user)

    return {
        "id": user.id,
        "email": user.email,
        "username": user.username,
        "is_email_verified": user.is_email_verified
    }
