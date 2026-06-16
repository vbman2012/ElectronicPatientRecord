from typing import List, Tuple, Optional
from sqlalchemy.orm import Session
from app.repositories.audit import audit_repository
from app.schemas.audit import AuditLogCreate

class AuditLogService:
    def log_action(
        self,
        db: Session,
        *,
        user_id: Optional[str] = None,
        action: str,
        entity_type: str,
        entity_id: Optional[str] = None,
        description: str,
        ip_address: Optional[str] = None
    ):
        log_in = AuditLogCreate(
            user_id=user_id,
            action=action,
            entity_type=entity_type,
            entity_id=entity_id,
            description=description,
            ip_address=ip_address
        )
        return audit_repository.create(db, obj_in=log_in)

    def get_logs(
        self,
        db: Session,
        *,
        user_id: Optional[str] = None,
        action: Optional[str] = None,
        entity_type: Optional[str] = None,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List, int]:
        return audit_repository.get_logs(
            db,
            user_id=user_id,
            action=action,
            entity_type=entity_type,
            skip=skip,
            limit=limit
        )

audit_service = AuditLogService()
