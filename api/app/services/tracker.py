from sqlalchemy.orm import Session
from typing import List, Any
from app.models.tracker import SugarReading, BloodPressureReading
from app.schemas.tracker import SugarReadingCreate, BloodPressureReadingCreate
from app.repositories.tracker import sugar_repository, bp_repository
from app.core.exceptions import NotFoundException

class TrackerService:
    # Sugar readings
    # Sugar readings
    def create_sugar_reading(
        self, db: Session, *, patient_id: Any, recorded_by_id: Any, obj_in: SugarReadingCreate
    ) -> SugarReading:
        db_obj = SugarReading(
            patient_id=patient_id,
            recorded_by_id=recorded_by_id,
            reading_value=obj_in.reading_value,
            reading_type=obj_in.reading_type,
            recorded_at=obj_in.recorded_at,
            notes=obj_in.notes,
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
            user_id=recorded_by_id,
            action="CREATE",
            entity_type="sugar",
            entity_id=db_obj.id,
            description=f"Logged glucose reading of {db_obj.reading_value} mg/dL ({db_obj.reading_type}) for patient {patient_name}"
        )
        return db_obj

    def list_sugar_readings(self, db: Session, *, patient_id: Any) -> List[SugarReading]:
        return sugar_repository.get_by_patient(db, patient_id=patient_id)

    def delete_sugar_reading(self, db: Session, *, reading_id: Any, actor_id: Any = None) -> SugarReading:
        reading = sugar_repository.get(db, id=reading_id)
        if not reading:
            raise NotFoundException("Sugar reading not found")
        
        from app.services.audit import audit_service
        from app.repositories.patient import patient_repository
        from sqlalchemy.orm import make_transient
        
        patient = patient_repository.get(db, id=reading.patient_id)
        patient_name = patient.full_name if patient else "Unknown"
        description = f"Deleted glucose log of {reading.reading_value} mg/dL ({reading.reading_type}) for patient {patient_name}"
        
        db.delete(reading)
        db.commit()
        make_transient(reading)
        
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="DELETE",
            entity_type="sugar",
            entity_id=reading_id,
            description=description
        )
        return reading

    # Blood Pressure readings
    def create_bp_reading(
        self, db: Session, *, patient_id: Any, recorded_by_id: Any, obj_in: BloodPressureReadingCreate
    ) -> BloodPressureReading:
        db_obj = BloodPressureReading(
            patient_id=patient_id,
            recorded_by_id=recorded_by_id,
            systolic=obj_in.systolic,
            diastolic=obj_in.diastolic,
            pulse=obj_in.pulse,
            recorded_at=obj_in.recorded_at,
            notes=obj_in.notes,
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
            user_id=recorded_by_id,
            action="CREATE",
            entity_type="bp",
            entity_id=db_obj.id,
            description=f"Logged BP reading of {db_obj.systolic}/{db_obj.diastolic} mmHg for patient {patient_name}"
        )
        return db_obj

    def list_bp_readings(self, db: Session, *, patient_id: Any) -> List[BloodPressureReading]:
        return bp_repository.get_by_patient(db, patient_id=patient_id)

    def delete_bp_reading(self, db: Session, *, reading_id: Any, actor_id: Any = None) -> BloodPressureReading:
        reading = bp_repository.get(db, id=reading_id)
        if not reading:
            raise NotFoundException("Blood pressure reading not found")
            
        from app.services.audit import audit_service
        from app.repositories.patient import patient_repository
        from sqlalchemy.orm import make_transient
        
        patient = patient_repository.get(db, id=reading.patient_id)
        patient_name = patient.full_name if patient else "Unknown"
        description = f"Deleted BP log of {reading.systolic}/{reading.diastolic} mmHg for patient {patient_name}"
        
        db.delete(reading)
        db.commit()
        make_transient(reading)
        
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="DELETE",
            entity_type="bp",
            entity_id=reading_id,
            description=description
        )
        return reading

tracker_service = TrackerService()
