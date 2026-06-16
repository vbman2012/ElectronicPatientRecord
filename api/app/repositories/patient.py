from datetime import datetime
from typing import List, Tuple, Optional, Any
from sqlalchemy import or_
from sqlalchemy.orm import Session
from app.models.patient import Patient
from app.schemas.patient import PatientCreate, PatientUpdate
from app.repositories.base import BaseRepository

class PatientRepository(BaseRepository[Patient, PatientCreate, PatientUpdate]):
    def generate_mrn(self, db: Session) -> str:
        current_year = datetime.now().year
        # Count total patients to generate incremental index
        count = db.query(self.model).count()
        index = count + 1
        return f"MRN-{current_year}-{index:04d}"

    def create_with_creator(self, db: Session, *, obj_in: PatientCreate, creator_id: Any) -> Patient:
        mrn = self.generate_mrn(db)
        obj_in_data = obj_in.model_dump()
        db_obj = self.model(
            patient_id=mrn,
            created_by_id=creator_id,
            **obj_in_data
        )
        db.add(db_obj)
        db.commit()
        db.refresh(db_obj)
        return db_obj

    def search_patients(
        self,
        db: Session,
        *,
        search: Optional[str] = None,
        gender: Optional[str] = None,
        blood_type: Optional[str] = None,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List[Patient], int]:
        query = db.query(self.model).filter(self.model.is_deleted == False)

        if search:
            search_filter = or_(
                self.model.full_name.ilike(f"%{search}%"),
                self.model.patient_id.ilike(f"%{search}%"),
                self.model.phone.ilike(f"%{search}%"),
            )
            query = query.filter(search_filter)

        if gender:
            query = query.filter(self.model.gender == gender)
            
        if blood_type:
            query = query.filter(self.model.blood_type == blood_type)

        total_count = query.count()
        patients = query.order_by(self.model.created_at.desc()).offset(skip).limit(limit).all()
        return patients, total_count

patient_repository = PatientRepository(Patient)
