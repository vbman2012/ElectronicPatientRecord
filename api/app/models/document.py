import uuid
from sqlalchemy import Column, String, Date, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.core.database import Base
from app.models.base import GUID, TimestampMixin, SoftDeleteMixin

class Document(Base, TimestampMixin, SoftDeleteMixin):
    __tablename__ = "documents"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    patient_id = Column(GUID, ForeignKey("patients.id", ondelete="CASCADE"), nullable=False)
    uploaded_by_id = Column(GUID, ForeignKey("users.id"), nullable=False)
    
    file_name = Column(String(255), nullable=False)
    file_path = Column(String(255), nullable=False)
    file_type = Column(String(100), nullable=False)
    category = Column(String(50), nullable=False) # prescription, lab_result, radiology, report, medical_image
    document_date = Column(Date, nullable=False)
    issuing_authority = Column(String(255), nullable=True)
    notes = Column(Text, nullable=True)
    tags = Column(String(255), nullable=True) # Comma-separated tags, compatible with both SQLite and Postgres

    # Relationships
    patient = relationship("Patient", back_populates="documents")
    uploaded_by = relationship("User")
