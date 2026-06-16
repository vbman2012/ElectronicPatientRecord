from fastapi import Depends
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
from typing import List

from app.core.config import settings
from app.core.exceptions import AuthException, ForbiddenException
from app.dependencies.db import get_db
from app.models.user import User
from app.repositories.user import user_repository
from app.core.security import decode_token

reusable_oauth2 = OAuth2PasswordBearer(
    tokenUrl=f"{settings.API_V1_STR}/auth/login"
)

def get_current_user(
    db: Session = Depends(get_db), token: str = Depends(reusable_oauth2)
) -> User:
    payload = decode_token(token)
    if not payload:
        raise AuthException("Could not validate credentials")
    
    token_type = payload.get("type")
    if token_type != "access":
        raise AuthException("Invalid token type")
        
    user_id = payload.get("sub")
    if not user_id:
        raise AuthException("Could not validate credentials")
        
    user = user_repository.get(db, id=user_id)
    if not user:
        raise AuthException("User not found")
    return user

def get_current_active_user(
    current_user: User = Depends(get_current_user),
) -> User:
    if not current_user.is_active:
        raise AuthException("Inactive user")
    return current_user

class RoleChecker:
    def __init__(self, allowed_roles: List[str]):
        self.allowed_roles = allowed_roles

    def __call__(
        self, current_user: User = Depends(get_current_active_user)
    ) -> User:
        if current_user.role not in self.allowed_roles:
            raise ForbiddenException("You do not have permission to perform this action")
        return current_user
