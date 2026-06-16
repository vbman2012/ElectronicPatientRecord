from typing import List, Tuple, Optional
from sqlalchemy.orm import Session
from app.models.audit import AuditLog
from app.schemas.audit import AuditLogCreate
from app.repositories.base import BaseRepository

class AuditLogRepository(BaseRepository[AuditLog, AuditLogCreate, AuditLogCreate]):
    def get_logs(
        self,
        db: Session,
        *,
        user_id: Optional[str] = None,
        action: Optional[str] = None,
        entity_type: Optional[str] = None,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List[AuditLog], int]:
        query = db.query(self.model)
        if user_id:
            query = query.filter(self.model.user_id == user_id)
        if action:
            query = query.filter(self.model.action == action)
        if entity_type:
            query = query.filter(self.model.entity_type == entity_type)
            
        total = query.count()
        items = query.order_by(self.model.timestamp.desc()).offset(skip).limit(limit).all()
        return items, total

audit_repository = AuditLogRepository(AuditLog)
