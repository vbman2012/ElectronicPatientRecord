from datetime import datetime
from uuid import UUID
from typing import Optional
from pydantic import BaseModel, Field

class SugarReadingBase(BaseModel):
    reading_value: float = Field(..., description="Glucose value in mg/dL or mmol/L")
    reading_type: str = Field(..., description="fasting, postprandial, bedtime, random")
    recorded_at: datetime
    notes: Optional[str] = None

class SugarReadingCreate(SugarReadingBase):
    pass

class SugarReadingResponse(SugarReadingBase):
    id: UUID
    patient_id: UUID
    recorded_by_id: UUID
    created_at: datetime

    model_config = {
        "from_attributes": True
    }


class BloodPressureReadingBase(BaseModel):
    systolic: int = Field(..., ge=40, le=250)
    diastolic: int = Field(..., ge=30, le=150)
    pulse: int = Field(..., ge=30, le=220)
    recorded_at: datetime
    notes: Optional[str] = None

class BloodPressureReadingCreate(BloodPressureReadingBase):
    pass

class BloodPressureReadingResponse(BloodPressureReadingBase):
    id: UUID
    patient_id: UUID
    recorded_by_id: UUID
    created_at: datetime

    model_config = {
        "from_attributes": True
    }
