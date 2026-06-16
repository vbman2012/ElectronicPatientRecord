import os
from datetime import date
from fastapi import APIRouter, Depends, Query, UploadFile, File, Form
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session
from typing import List, Optional

from app.dependencies.db import get_db
from app.dependencies.auth import get_current_active_user
from app.schemas.patient import PatientResponse, PatientCreate, PatientUpdate
from app.schemas.visit import VisitResponse, VisitCreate, VisitUpdate
from app.schemas.document import DocumentResponse, DocumentCreate
from app.schemas.tracker import SugarReadingResponse, SugarReadingCreate, BloodPressureReadingResponse, BloodPressureReadingCreate
from app.services.patient import patient_service
from app.services.visit import visit_service
from app.services.document import document_service
from app.services.tracker import tracker_service
from app.models.user import User
from app.core.exceptions import BadRequestException, NotFoundException

router = APIRouter()


@router.get("")
def list_patients(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
    search: Optional[str] = Query(None),
    gender: Optional[str] = Query(None),
    blood_type: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
):
    """
    List, search, and filter patients.
    """
    skip = (page - 1) * size
    items, total = patient_service.list_patients(
        db, search=search, gender=gender, blood_type=blood_type, skip=skip, limit=size
    )
    # Return items matching schema or direct list of items
    return {
        "items": [PatientResponse.model_validate(item) for item in items],
        "total": total,
        "page": page,
        "size": size,
    }


@router.post("", response_model=PatientResponse)
def create_patient(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
    *,
    patient_in: PatientCreate,
):
    """
    Register a new patient.
    """
    return patient_service.create_patient(db, obj_in=patient_in, creator_id=current_user.id)


@router.get("/{patient_id}", response_model=PatientResponse)
def get_patient(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Retrieve a patient by ID.
    """
    return patient_service.get_patient(db, patient_id=patient_id)


@router.put("/{patient_id}", response_model=PatientResponse)
def update_patient(
    patient_id: str,
    patient_in: PatientUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Update patient demographics.
    """
    return patient_service.update_patient(db, patient_id=patient_id, obj_in=patient_in, actor_id=current_user.id)


@router.delete("/{patient_id}", response_model=PatientResponse)
def delete_patient(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Soft delete a patient record.
    """
    return patient_service.delete_patient(db, patient_id=patient_id, actor_id=current_user.id)


@router.get("/{patient_id}/timeline")
def get_patient_timeline(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Get unified chronological timeline feed for a patient.
    """
    return patient_service.get_timeline(db, patient_id=patient_id)


@router.post("/{patient_id}/visits", response_model=VisitResponse)
def create_patient_visit(
    patient_id: str,
    visit_in: VisitCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Create a new consult visit for a patient.
    """
    patient_service.get_patient(db, patient_id=patient_id)
    return visit_service.create_visit(
        db, patient_id=patient_id, doctor_id=current_user.id, obj_in=visit_in
    )


@router.get("/{patient_id}/visits", response_model=List[VisitResponse])
def list_patient_visits(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    List all visits for a patient.
    """
    return visit_service.list_patient_visits(db, patient_id=patient_id)


@router.put("/{patient_id}/visits/{visit_id}", response_model=VisitResponse)
def update_patient_visit(
    patient_id: str,
    visit_id: str,
    visit_in: VisitUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Update a consult visit.
    """
    visit = visit_service.get_visit(db, visit_id=visit_id)
    if str(visit.patient_id) != patient_id:
        raise BadRequestException("Visit does not belong to this patient")
    return visit_service.update_visit(db, visit_id=visit_id, obj_in=visit_in, actor_id=current_user.id)


@router.delete("/{patient_id}/visits/{visit_id}", response_model=VisitResponse)
def delete_patient_visit(
    patient_id: str,
    visit_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Soft delete a consult visit.
    """
    visit = visit_service.get_visit(db, visit_id=visit_id)
    if str(visit.patient_id) != patient_id:
        raise BadRequestException("Visit does not belong to this patient")
    return visit_service.delete_visit(db, visit_id=visit_id, actor_id=current_user.id)


@router.post("/documents/process-scan")
def process_scanned_image(
    current_user: User = Depends(get_current_active_user),
    file: UploadFile = File(...),
    mode: str = Form("color_enhanced"),
    auto_crop: bool = Form(True),
    language: str = Form("eng+ara"),
):
    """
    Process captured document image using OpenCV (perspective warp, lighting enhancement)
    and PyTesseract (OCR). Returns enhanced image (Base64 JPEG) and OCR text.
    """
    from app.utils.scanner import process_scan, run_ocr
    import base64
    import cv2
    
    try:
        # Read uploaded image bytes
        contents = file.file.read()
        
        # Run scanning pipeline
        processed_img = process_scan(contents, mode=mode, auto_crop=auto_crop)
        
        # Run OCR
        ocr_text = run_ocr(processed_img, lang=language)
        
        # Encode processed image back to base64 JPEG
        _, encoded_img = cv2.imencode(".jpg", processed_img)
        base64_img = base64.b64encode(encoded_img).decode("utf-8")
        
        return {
            "processed_image": f"data:image/jpeg;base64,{base64_img}",
            "ocr_text": ocr_text
        }
    except Exception as e:
        raise BadRequestException(f"Failed to process scan: {str(e)}")


@router.post("/{patient_id}/documents", response_model=DocumentResponse)
def upload_patient_document(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
    file: UploadFile = File(...),
    file_name: str = Form(...),
    category: str = Form(...),
    document_date: str = Form(...),
    issuing_authority: Optional[str] = Form(None),
    notes: Optional[str] = Form(None),
    tags: Optional[str] = Form(None),
    save_as_pdf: bool = Form(False),
):
    """
    Upload a medical document for a patient.
    """
    patient_service.get_patient(db, patient_id=patient_id)
    
    try:
        doc_date = date.fromisoformat(document_date)
    except ValueError:
        raise BadRequestException("Invalid document_date format. Use YYYY-MM-DD.")
        
    doc_in = DocumentCreate(
        file_name=file_name,
        category=category,
        document_date=doc_date,
        issuing_authority=issuing_authority,
        notes=notes,
        tags=tags
    )
    
    return document_service.create_document(
        db, patient_id=patient_id, uploaded_by_id=current_user.id, file=file, metadata=doc_in, save_as_pdf=save_as_pdf
    )


@router.get("/{patient_id}/documents", response_model=List[DocumentResponse])
def list_patient_documents(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    List all medical documents for a patient.
    """
    return document_service.list_patient_documents(db, patient_id=patient_id)


@router.get("/{patient_id}/documents/{doc_id}/download")
def download_patient_document(
    patient_id: str,
    doc_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Download or serve raw medical document file.
    """
    doc = document_service.get_document(db, doc_id=doc_id)
    if str(doc.patient_id) != patient_id:
        raise BadRequestException("Document does not belong to this patient")
        
    if not os.path.exists(doc.file_path):
        raise NotFoundException("Physical file not found on disk")
        
    return FileResponse(
        path=doc.file_path,
        media_type=doc.file_type,
        filename=doc.file_name
    )


@router.delete("/{patient_id}/documents/{doc_id}", response_model=DocumentResponse)
def delete_patient_document(
    patient_id: str,
    doc_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Soft delete a medical document.
    """
    doc = document_service.get_document(db, doc_id=doc_id)
    if str(doc.patient_id) != patient_id:
        raise BadRequestException("Document does not belong to this patient")
    return document_service.delete_document(db, doc_id=doc_id, actor_id=current_user.id)


@router.post("/{patient_id}/sugar", response_model=SugarReadingResponse)
def log_patient_sugar(
    patient_id: str,
    reading_in: SugarReadingCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Log a new blood glucose reading.
    """
    patient_service.get_patient(db, patient_id=patient_id)
    return tracker_service.create_sugar_reading(
        db, patient_id=patient_id, recorded_by_id=current_user.id, obj_in=reading_in
    )


@router.get("/{patient_id}/sugar", response_model=List[SugarReadingResponse])
def list_patient_sugar(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    List glucose logs for a patient.
    """
    return tracker_service.list_sugar_readings(db, patient_id=patient_id)


@router.delete("/{patient_id}/sugar/{reading_id}", response_model=SugarReadingResponse)
def delete_patient_sugar(
    patient_id: str,
    reading_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Delete a glucose log.
    """
    reading = tracker_service.delete_sugar_reading(db, reading_id=reading_id, actor_id=current_user.id)
    return reading


@router.post("/{patient_id}/bp", response_model=BloodPressureReadingResponse)
def log_patient_bp(
    patient_id: str,
    reading_in: BloodPressureReadingCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Log a new blood pressure/pulse reading.
    """
    patient_service.get_patient(db, patient_id=patient_id)
    return tracker_service.create_bp_reading(
        db, patient_id=patient_id, recorded_by_id=current_user.id, obj_in=reading_in
    )


@router.get("/{patient_id}/bp", response_model=List[BloodPressureReadingResponse])
def list_patient_bp(
    patient_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    List blood pressure logs for a patient.
    """
    return tracker_service.list_bp_readings(db, patient_id=patient_id)


@router.delete("/{patient_id}/bp/{reading_id}", response_model=BloodPressureReadingResponse)
def delete_patient_bp(
    patient_id: str,
    reading_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    """
    Delete a blood pressure log.
    """
    reading = tracker_service.delete_bp_reading(db, reading_id=reading_id, actor_id=current_user.id)
    return reading
