import os
import uuid
from sqlalchemy.orm import Session
from fastapi import UploadFile
from typing import List, Any, Tuple
from app.models.document import Document
from app.schemas.document import DocumentCreate, DocumentUpdate
from app.repositories.document import document_repository
from app.core.config import settings
from app.core.exceptions import NotFoundException

class DocumentService:
    def _save_file(self, file: UploadFile) -> Tuple[str, str]:
        # Ensure uploads folder exists
        upload_path = settings.UPLOAD_DIR
        os.makedirs(upload_path, exist_ok=True)
        
        # Make filename unique to prevent overrides
        unique_id = uuid.uuid4().hex
        clean_filename = f"{unique_id}_{file.filename}"
        file_path = os.path.join(upload_path, clean_filename)
        
        # Save file bytes
        with open(file_path, "wb") as f:
            f.write(file.file.read())
            
        return file_path, file.content_type or "application/octet-stream"

    def create_document(
        self,
        db: Session,
        *,
        patient_id: Any,
        uploaded_by_id: Any,
        file: UploadFile,
        metadata: DocumentCreate,
        save_as_pdf: bool = False
    ) -> Document:
        if save_as_pdf and (file.content_type and file.content_type.startswith("image/")):
            from PIL import Image
            import io
            
            # Read image bytes
            image_bytes = file.file.read()
            # Open in Pillow
            img = Image.open(io.BytesIO(image_bytes))
            
            # Create a new unique file name with .pdf extension
            upload_path = settings.UPLOAD_DIR
            os.makedirs(upload_path, exist_ok=True)
            unique_id = uuid.uuid4().hex
            
            clean_filename = f"{unique_id}_scanned_document.pdf"
            file_path = os.path.join(upload_path, clean_filename)
            
            # Convert and save as PDF
            img.convert("RGB").save(file_path, format="PDF")
            file_type = "application/pdf"
            
            # Ensure file_name ends with .pdf
            file_name = metadata.file_name
            if not file_name.lower().endswith(".pdf"):
                file_name = f"{file_name}.pdf"
        else:
            file_path, file_type = self._save_file(file)
            file_name = metadata.file_name
        
        db_obj = Document(
            patient_id=patient_id,
            uploaded_by_id=uploaded_by_id,
            file_name=file_name,
            file_path=file_path,
            file_type=file_type,
            category=metadata.category,
            document_date=metadata.document_date,
            issuing_authority=metadata.issuing_authority,
            notes=metadata.notes,
            tags=metadata.tags,
        )
        db.add(db_obj)
        db.commit()
        db.refresh(db_obj)
        
        from app.services.audit import audit_service
        from app.repositories.patient import patient_repository
        patient = patient_repository.get(db, id=patient_id)
        patient_name = patient.full_name if patient else "Unknown"
        audit_service.log_action(
            db,
            user_id=uploaded_by_id,
            action="UPLOAD",
            entity_type="document",
            entity_id=db_obj.id,
            description=f"Uploaded medical file {db_obj.file_name} under category {db_obj.category} for patient {patient_name}"
        )
        return db_obj

    def get_document(self, db: Session, *, doc_id: Any) -> Document:
        doc = document_repository.get(db, id=doc_id)
        if not doc or doc.is_deleted:
            raise NotFoundException("Document not found")
        return doc

    def delete_document(self, db: Session, *, doc_id: Any, actor_id: Any = None) -> Document:
        doc = self.get_document(db, doc_id=doc_id)
        deleted_doc = document_repository.remove(db, id=doc_id)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="DELETE",
            entity_type="document",
            entity_id=deleted_doc.id,
            description=f"Deleted document {deleted_doc.file_name} of category {deleted_doc.category} for patient {deleted_doc.patient.full_name if deleted_doc.patient else 'Unknown'}"
        )
        return deleted_doc

    def list_patient_documents(self, db: Session, *, patient_id: Any) -> List[Document]:
        return document_repository.get_by_patient(db, patient_id=patient_id)

document_service = DocumentService()
