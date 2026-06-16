from datetime import date, datetime
from uuid import UUID
from typing import Optional
from pydantic import BaseModel, Field

class DocumentBase(BaseModel):
    file_name: str
    category: str = Field(..., description="prescription, lab_result, radiology, report, medical_image")
    document_date: date
    issuing_authority: Optional[str] = None
    notes: Optional[str] = None
    tags: Optional[str] = None # Comma-separated tags

class DocumentCreate(DocumentBase):
    pass

class DocumentUpdate(BaseModel):
    file_name: Optional[str] = None
    category: Optional[str] = None
    document_date: Optional[date] = None
    issuing_authority: Optional[str] = None
    notes: Optional[str] = None
    tags: Optional[str] = None

class DocumentResponse(DocumentBase):
    id: UUID
    patient_id: UUID
    uploaded_by_id: UUID
    file_path: str
    file_type: str
    created_at: datetime
    updated_at: datetime

    model_config = {
        "from_attributes": True
    }
