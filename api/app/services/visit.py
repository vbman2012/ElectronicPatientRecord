from sqlalchemy.orm import Session
from typing import List, Any
from app.models.visit import Visit
from app.schemas.visit import VisitCreate, VisitUpdate
from app.repositories.visit import visit_repository
from app.core.exceptions import NotFoundException

class VisitService:
    def create_visit(self, db: Session, *, patient_id: Any, doctor_id: Any, obj_in: VisitCreate) -> Visit:
        obj_in_data = obj_in.model_dump()
        db_obj = Visit(
            patient_id=patient_id,
            doctor_id=doctor_id,
            **obj_in_data
        )
        db.add(db_obj)
        db.commit()
        db.refresh(db_obj)
        
        from app.services.audit import audit_service
        from app.repositories.patient import patient_repository
        patient = patient_repository.get(db, id=patient_id)
        patient_name = patient.full_name if patient else "Unknown"
        audit_service.log_action(
            db,
            user_id=doctor_id,
            action="CREATE",
            entity_type="visit",
            entity_id=db_obj.id,
            description=f"Recorded consult visit for patient {patient_name} with diagnosis: {db_obj.diagnosis}"
        )
        return db_obj

    def get_visit(self, db: Session, *, visit_id: Any) -> Visit:
        visit = visit_repository.get(db, id=visit_id)
        if not visit or visit.is_deleted:
            raise NotFoundException("Visit not found")
        return visit

    def update_visit(self, db: Session, *, visit_id: Any, obj_in: VisitUpdate, actor_id: Any = None) -> Visit:
        visit = self.get_visit(db, visit_id=visit_id)
        updated_visit = visit_repository.update(db, db_obj=visit, obj_in=obj_in)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="UPDATE",
            entity_type="visit",
            entity_id=updated_visit.id,
            description=f"Updated consult visit for patient {updated_visit.patient.full_name if updated_visit.patient else 'Unknown'}"
        )
        return updated_visit

    def delete_visit(self, db: Session, *, visit_id: Any, actor_id: Any = None) -> Visit:
        visit = self.get_visit(db, visit_id=visit_id)
        deleted_visit = visit_repository.remove(db, id=visit_id)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="DELETE",
            entity_type="visit",
            entity_id=deleted_visit.id,
            description=f"Deleted consult visit for patient {deleted_visit.patient.full_name if deleted_visit.patient else 'Unknown'}"
        )
        return deleted_visit

    def list_patient_visits(self, db: Session, *, patient_id: Any) -> List[Visit]:
        return visit_repository.get_by_patient(db, patient_id=patient_id)

visit_service = VisitService()
