import uuid
from datetime import datetime
from pydantic import BaseModel, ConfigDict
from typing import Optional

class AuditLogBase(BaseModel):
    action: str
    entity_type: str
    entity_id: Optional[uuid.UUID] = None
    description: str
    ip_address: Optional[str] = None

class AuditLogCreate(AuditLogBase):
    user_id: Optional[uuid.UUID] = None

class UserMinResponse(BaseModel):
    id: uuid.UUID
    email: str
    full_name: str
    role: str
    
    model_config = ConfigDict(from_attributes=True)

class AuditLogResponse(AuditLogBase):
    id: uuid.UUID
    user_id: Optional[uuid.UUID] = None
    timestamp: datetime
    user: Optional[UserMinResponse] = None

    model_config = ConfigDict(from_attributes=True)
