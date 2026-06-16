import uuid
from datetime import datetime, timezone
from sqlalchemy import Column, String, Text, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from app.core.database import Base
from app.models.base import GUID

class AuditLog(Base):
    __tablename__ = "audit_logs"

    id = Column(GUID, primary_key=True, default=uuid.uuid4)
    user_id = Column(GUID, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    action = Column(String(50), nullable=False) # CREATE, UPDATE, DELETE, LOGIN, UPLOAD, etc.
    entity_type = Column(String(50), nullable=False) # patient, visit, document, sugar, bp, user
    entity_id = Column(GUID, nullable=True) # UUID of the target resource
    description = Column(Text, nullable=False)
    ip_address = Column(String(45), nullable=True) # Supports IPv4 and IPv6 lengths
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    # Relationships
    user = relationship("User")
