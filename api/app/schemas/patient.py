from datetime import date, datetime
from uuid import UUID
from typing import Optional
from pydantic import BaseModel, Field

class PatientBase(BaseModel):
    full_name: str = Field(..., min_length=2, max_length=255)
    gender: str = Field(..., description="male, female, other")
    date_of_birth: date
    phone: Optional[str] = None
    address: Optional[str] = None
    blood_type: Optional[str] = Field(None, max_length=10)
    allergies: Optional[str] = None
    chronic_diseases: Optional[str] = None
    notes: Optional[str] = None

class PatientCreate(PatientBase):
    pass

class PatientUpdate(BaseModel):
    full_name: Optional[str] = Field(None, min_length=2, max_length=255)
    gender: Optional[str] = None
    date_of_birth: Optional[date] = None
    phone: Optional[str] = None
    address: Optional[str] = None
    blood_type: Optional[str] = Field(None, max_length=10)
    allergies: Optional[str] = None
    chronic_diseases: Optional[str] = None
    notes: Optional[str] = None

class PatientResponse(PatientBase):
    id: UUID
    patient_id: str
    created_by_id: Optional[UUID]
    created_at: datetime
    updated_at: datetime

    model_config = {
        "from_attributes": True
    }
