import uuid
from sqlalchemy import Column, String, Boolean
from app.core.database import Base
from app.models.base import GUID, TimestampMixin

class User(Base, TimestampMixin):
    __tablename__ = "users"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    email = Column(String(255), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    full_name = Column(String(255), nullable=False)
    role = Column(String(50), default="receptionist", nullable=False) # super_admin, doctor, nurse, receptionist, lab_technician
    is_active = Column(Boolean, default=True, nullable=False)
