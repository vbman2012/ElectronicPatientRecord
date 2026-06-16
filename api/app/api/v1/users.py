from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import List

from app.dependencies.db import get_db
from app.dependencies.auth import RoleChecker, get_current_active_user
from app.schemas.user import UserResponse, UserCreate, UserUpdate
from app.models.user import User
from app.services.user import user_service
from app.repositories.user import user_repository
from app.core.exceptions import NotFoundException

router = APIRouter(dependencies=[Depends(RoleChecker(["super_admin"]))])


@router.get("", response_model=List[UserResponse])
def list_users(
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1),
):
    """
    List all users (Super Admin only).
    """
    return user_repository.get_multi(db, skip=skip, limit=limit)


@router.post("", response_model=UserResponse)
def create_user(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
    *,
    user_in: UserCreate,
):
    """
    Create a new system user (Super Admin only).
    """
    return user_service.create_user(db, obj_in=user_in, actor_id=current_user.id)


@router.get("/{user_id}", response_model=UserResponse)
def get_user(
    user_id: str,
    db: Session = Depends(get_db),
):
    """
    Retrieve user by ID (Super Admin only).
    """
    user = user_repository.get(db, id=user_id)
    if not user:
        raise NotFoundException("User not found")
    return user


@router.put("/{user_id}", response_model=UserResponse)
def update_user(
    user_id: str,
    user_in: UserUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Update user by ID (Super Admin only).
    """
    return user_service.update_user(db, user_id=user_id, obj_in=user_in, actor_id=current_user.id)


@router.delete("/{user_id}", response_model=UserResponse)
def delete_user(
    user_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Delete a user (Super Admin only).
    """
    user = user_repository.get(db, id=user_id)
    if not user:
        raise NotFoundException("User not found")
    
    removed_user = user_repository.remove(db, id=user_id)
    
    from app.services.audit import audit_service
    audit_service.log_action(
        db,
        user_id=current_user.id,
        action="DELETE",
        entity_type="user",
        entity_id=user.id,
        description=f"Deleted user {user.email}"
    )
    return removed_user
