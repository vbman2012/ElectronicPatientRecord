import uuid
from sqlalchemy import Column, String, Date, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.core.database import Base
from app.models.base import GUID, TimestampMixin, SoftDeleteMixin

class Patient(Base, TimestampMixin, SoftDeleteMixin):
    __tablename__ = "patients"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    patient_id = Column(String(50), unique=True, index=True, nullable=False) # e.g. MRN-2026-0001
    full_name = Column(String(255), index=True, nullable=False)
    gender = Column(String(20), nullable=False)
    date_of_birth = Column(Date, nullable=False)
    phone = Column(String(50), index=True, nullable=True)
    address = Column(Text, nullable=True)
    blood_type = Column(String(10), nullable=True)
    allergies = Column(Text, nullable=True)
    chronic_diseases = Column(Text, nullable=True)
    notes = Column(Text, nullable=True)
    
    created_by_id = Column(GUID, ForeignKey("users.id"), nullable=True)

    # Relationships
    created_by = relationship("User")
    visits = relationship("Visit", back_populates="patient", cascade="all, delete-orphan")
    documents = relationship("Document", back_populates="patient", cascade="all, delete-orphan")
    sugar_readings = relationship("SugarReading", back_populates="patient", cascade="all, delete-orphan")
    bp_readings = relationship("BloodPressureReading", back_populates="patient", cascade="all, delete-orphan")
