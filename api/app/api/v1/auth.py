from fastapi import APIRouter, Depends, Body
from sqlalchemy.orm import Session

from app.dependencies.db import get_db
from app.dependencies.auth import get_current_active_user
from app.schemas.auth import Token, LoginRequest
from app.schemas.user import UserResponse, UserPasswordReset
from app.services.auth import auth_service
from app.services.user import user_service
from app.models.user import User

router = APIRouter()


@router.post("/login", response_model=Token)
def login(
    db: Session = Depends(get_db),
    login_data: LoginRequest = Body(...),
):
    """
    Authenticate user and return access/refresh tokens.
    """
    access_token, refresh_token, _ = auth_service.login(
        db, email=login_data.email, password=login_data.password
    )
    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer",
    }


@router.post("/refresh", response_model=Token)
def refresh_token(
    db: Session = Depends(get_db),
    refresh_token: str = Body(..., embed=True),
):
    """
    Refresh access token using a valid refresh token.
    """
    access_token, new_refresh_token = auth_service.refresh(db, refresh_token=refresh_token)
    return {
        "access_token": access_token,
        "refresh_token": new_refresh_token,
        "token_type": "bearer",
    }


@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_active_user)):
    """
    Get current logged-in user profile.
    """
    return current_user


@router.post("/reset-password")
def reset_password(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
    password_data: UserPasswordReset = Body(...),
):
    """
    Reset user password after verifying old password.
    """
    user_service.reset_password(
        db,
        user=current_user,
        old_password=password_data.old_password,
        new_password=password_data.new_password,
    )
    return {"detail": "Password reset successfully"}
