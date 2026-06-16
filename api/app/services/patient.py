from sqlalchemy.orm import Session
from typing import List, Tuple, Optional, Any
from app.models.patient import Patient
from app.schemas.patient import PatientCreate, PatientUpdate
from app.repositories.patient import patient_repository
from app.core.exceptions import NotFoundException

class PatientService:
    def create_patient(self, db: Session, *, obj_in: PatientCreate, creator_id: Any) -> Patient:
        patient = patient_repository.create_with_creator(db, obj_in=obj_in, creator_id=creator_id)
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=creator_id,
            action="CREATE",
            entity_type="patient",
            entity_id=patient.id,
            description=f"Registered patient {patient.full_name} (MRN: {patient.patient_id})"
        )
        return patient

    def get_patient(self, db: Session, *, patient_id: Any) -> Patient:
        patient = patient_repository.get(db, id=patient_id)
        if not patient:
            raise NotFoundException("Patient not found")
        return patient

    def update_patient(self, db: Session, *, patient_id: Any, obj_in: PatientUpdate, actor_id: Any = None) -> Patient:
        patient = self.get_patient(db, patient_id=patient_id)
        updated_patient = patient_repository.update(db, db_obj=patient, obj_in=obj_in)
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="UPDATE",
            entity_type="patient",
            entity_id=updated_patient.id,
            description=f"Updated demographic info for patient {updated_patient.full_name}"
        )
        return updated_patient

    def delete_patient(self, db: Session, *, patient_id: Any, actor_id: Any = None) -> Patient:
        patient = self.get_patient(db, patient_id=patient_id)
        deleted_patient = patient_repository.remove(db, id=patient_id)
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="DELETE",
            entity_type="patient",
            entity_id=deleted_patient.id,
            description=f"Soft deleted patient record {deleted_patient.full_name} (MRN: {deleted_patient.patient_id})"
        )
        return deleted_patient

    def list_patients(
        self,
        db: Session,
        *,
        search: Optional[str] = None,
        gender: Optional[str] = None,
        blood_type: Optional[str] = None,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List[Patient], int]:
        return patient_repository.search_patients(
            db,
            search=search,
            gender=gender,
            blood_type=blood_type,
            skip=skip,
            limit=limit
        )

    def get_timeline(self, db: Session, *, patient_id: Any) -> List[dict]:
        patient = self.get_patient(db, patient_id=patient_id)
        
        timeline = []
        
        # 1. Fetch visits
        from app.repositories.visit import visit_repository
        visits = visit_repository.get_by_patient(db, patient_id=patient_id)
        for visit in visits:
            timeline.append({
                "id": str(visit.id),
                "date": visit.date.isoformat() if visit.date else visit.created_at.isoformat(),
                "event_type": "visit",
                "title": f"Visit Consult - {visit.diagnosis or 'No Diagnosis'}",
                "subtitle": f"Examined by {visit.doctor.full_name if visit.doctor else 'System'}",
                "details": {
                    "symptoms": visit.symptoms,
                    "diagnosis": visit.diagnosis,
                    "treatment": visit.treatment,
                    "prescription": visit.prescription,
                    "notes": visit.notes,
                }
            })
            
        # 2. Fetch documents
        if hasattr(patient, "documents"):
            for doc in [d for d in patient.documents if not d.is_deleted]:
                timeline.append({
                    "id": str(doc.id),
                    "date": doc.document_date.isoformat() if doc.document_date else doc.created_at.isoformat(),
                    "event_type": "document",
                    "title": f"Medical Document - {doc.file_name}",
                    "subtitle": f"Category: {doc.category} | Authority: {doc.issuing_authority or 'Unknown'}",
                    "details": {
                        "category": doc.category,
                        "file_type": doc.file_type,
                        "issuing_authority": doc.issuing_authority,
                        "tags": doc.tags,
                        "notes": doc.notes,
                    }
                })

        # 3. Fetch sugar readings
        if hasattr(patient, "sugar_readings"):
            for reading in patient.sugar_readings:
                timeline.append({
                    "id": str(reading.id),
                    "date": reading.recorded_at.isoformat(),
                    "event_type": "sugar",
                    "title": f"Blood Glucose: {reading.reading_value} mg/dL",
                    "subtitle": f"Type: {reading.reading_type}",
                    "details": {
                        "reading_value": reading.reading_value,
                        "reading_type": reading.reading_type,
                        "notes": reading.notes,
                    }
                })

        # 4. Fetch blood pressure readings
        if hasattr(patient, "bp_readings"):
            for reading in patient.bp_readings:
                timeline.append({
                    "id": str(reading.id),
                    "date": reading.recorded_at.isoformat(),
                    "event_type": "bp",
                    "title": f"Blood Pressure: {reading.systolic}/{reading.diastolic} mmHg",
                    "subtitle": f"Pulse: {reading.pulse} bpm",
                    "details": {
                        "systolic": reading.systolic,
                        "diastolic": reading.diastolic,
                        "pulse": reading.pulse,
                        "notes": reading.notes,
                    }
                })

        # Sort DESC
        timeline.sort(key=lambda x: x["date"], reverse=True)
        return timeline

patient_service = PatientService()
