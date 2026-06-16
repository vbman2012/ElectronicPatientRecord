from sqlalchemy.orm import Session
from typing import Optional, Tuple
from app.models.user import User
from app.repositories.user import user_repository
from app.core.security import verify_password, create_access_token, create_refresh_token, decode_token
from app.core.exceptions import AuthException

class AuthService:
    def authenticate(self, db: Session, email: str, password: str) -> Optional[User]:
        user = user_repository.get_by_email(db, email=email)
        if not user:
            return None
        if not verify_password(password, user.hashed_password):
            return None
        if not user.is_active:
            return None
        return user

    def login(self, db: Session, email: str, password: str) -> Tuple[str, str, User]:
        user = self.authenticate(db, email, password)
        if not user:
            raise AuthException("Incorrect email or password")
        
        access_token = create_access_token(subject=user.id)
        refresh_token = create_refresh_token(subject=user.id)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=user.id,
            action="LOGIN",
            entity_type="user",
            entity_id=user.id,
            description=f"User {user.email} successfully logged in"
        )
        
        return access_token, refresh_token, user

    def refresh(self, db: Session, refresh_token: str) -> Tuple[str, str]:
        payload = decode_token(refresh_token)
        if not payload or payload.get("type") != "refresh":
            raise AuthException("Invalid refresh token")
        
        user_id = payload.get("sub")
        if not user_id:
            raise AuthException("Invalid refresh token payload")
            
        user = user_repository.get(db, id=user_id)
        if not user or not user.is_active:
            raise AuthException("User not found or inactive")
            
        access_token = create_access_token(subject=user.id)
        new_refresh_token = create_refresh_token(subject=user.id)
        return access_token, new_refresh_token

auth_service = AuthService()
