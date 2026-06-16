from typing import List, Any
from sqlalchemy.orm import Session
from app.models.document import Document
from app.schemas.document import DocumentCreate, DocumentUpdate
from app.repositories.base import BaseRepository

class DocumentRepository(BaseRepository[Document, DocumentCreate, DocumentUpdate]):
    def get_by_patient(self, db: Session, patient_id: Any) -> List[Document]:
        return (
            db.query(self.model)
            .filter(self.model.patient_id == patient_id, self.model.is_deleted == False)
            .order_by(self.model.created_at.desc())
            .all()
        )

document_repository = DocumentRepository(Document)
