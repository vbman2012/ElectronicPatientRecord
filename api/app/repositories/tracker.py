from typing import List, Any
from sqlalchemy.orm import Session
from app.models.tracker import SugarReading, BloodPressureReading
from app.schemas.tracker import SugarReadingCreate, BloodPressureReadingCreate
from app.repositories.base import BaseRepository

class SugarReadingRepository(BaseRepository[SugarReading, SugarReadingCreate, Any]):
    def get_by_patient(self, db: Session, patient_id: Any) -> List[SugarReading]:
        return (
            db.query(self.model)
            .filter(self.model.patient_id == patient_id)
            .order_by(self.model.recorded_at.desc())
            .all()
        )


class BloodPressureReadingRepository(BaseRepository[BloodPressureReading, BloodPressureReadingCreate, Any]):
    def get_by_patient(self, db: Session, patient_id: Any) -> List[BloodPressureReading]:
        return (
            db.query(self.model)
            .filter(self.model.patient_id == patient_id)
            .order_by(self.model.recorded_at.desc())
            .all()
        )

sugar_repository = SugarReadingRepository(SugarReading)
bp_repository = BloodPressureReadingRepository(BloodPressureReading)
