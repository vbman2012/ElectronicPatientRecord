import uuid
from sqlalchemy import Column, Integer, Float, String, Text, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from app.core.database import Base
from app.models.base import GUID, TimestampMixin

class SugarReading(Base, TimestampMixin):
    __tablename__ = "sugar_readings"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    patient_id = Column(GUID, ForeignKey("patients.id", ondelete="CASCADE"), nullable=False)
    recorded_by_id = Column(GUID, ForeignKey("users.id"), nullable=False)
    
    reading_value = Column(Float, nullable=False) # e.g. 120.5 (mg/dL or mmol/L)
    reading_type = Column(String(50), nullable=False) # fasting, postprandial, bedtime, random
    recorded_at = Column(DateTime, nullable=False)
    notes = Column(Text, nullable=True)

    # Relationships
    patient = relationship("Patient", back_populates="sugar_readings")
    recorded_by = relationship("User")


class BloodPressureReading(Base, TimestampMixin):
    __tablename__ = "blood_pressure_readings"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    patient_id = Column(GUID, ForeignKey("patients.id", ondelete="CASCADE"), nullable=False)
    recorded_by_id = Column(GUID, ForeignKey("users.id"), nullable=False)
    
    systolic = Column(Integer, nullable=False) # e.g. 120
    diastolic = Column(Integer, nullable=False) # e.g. 80
    pulse = Column(Integer, nullable=False) # e.g. 72 (beats per minute)
    recorded_at = Column(DateTime, nullable=False)
    notes = Column(Text, nullable=True)

    # Relationships
    patient = relationship("Patient", back_populates="bp_readings")
    recorded_by = relationship("User")
