from typing import List, Any
from sqlalchemy.orm import Session
from app.models.visit import Visit
from app.schemas.visit import VisitCreate, VisitUpdate
from app.repositories.base import BaseRepository

class VisitRepository(BaseRepository[Visit, VisitCreate, VisitUpdate]):
    def get_by_patient(self, db: Session, patient_id: Any) -> List[Visit]:
        return (
            db.query(self.model)
            .filter(self.model.patient_id == patient_id, self.model.is_deleted == False)
            .order_by(self.model.date.desc())
            .all()
        )

visit_repository = VisitRepository(Visit)
