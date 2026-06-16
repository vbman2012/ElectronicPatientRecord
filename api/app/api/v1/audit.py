from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List

from app.dependencies.db import get_db
from app.dependencies.auth import RoleChecker
from app.schemas.audit import AuditLogResponse
from app.services.audit import audit_service

router = APIRouter(dependencies=[Depends(RoleChecker(["super_admin"]))])

@router.get("")
def list_audit_logs(
    db: Session = Depends(get_db),
    user_id: Optional[str] = Query(None),
    action: Optional[str] = Query(None),
    entity_type: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
):
    """
    List audit logs (Super Admin only).
    """
    skip = (page - 1) * size
    items, total = audit_service.get_logs(
        db,
        user_id=user_id,
        action=action,
        entity_type=entity_type,
        skip=skip,
        limit=size
    )
    return {
        "items": [AuditLogResponse.model_validate(item) for item in items],
        "total": total,
        "page": page,
        "size": size,
    }
