from datetime import datetime, timezone
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import Dict, Any

from app.dependencies.db import get_db
from app.dependencies.auth import get_current_active_user
from app.models.user import User
from app.models.patient import Patient
from app.models.visit import Visit
from app.models.document import Document
from app.models.tracker import SugarReading, BloodPressureReading
from app.models.audit import AuditLog
from app.schemas.audit import AuditLogResponse

router = APIRouter()

@router.get("/summary")
def get_dashboard_summary(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
) -> Dict[str, Any]:
    """
    Get dashboard overview statistics and recent activities feed.
    """
    total_patients = db.query(Patient).filter(Patient.is_deleted == False).count()
    
    # Calculate visits today (since midnight UTC)
    today_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    visits_today = db.query(Visit).filter(Visit.is_deleted == False, Visit.date >= today_start).count()
    
    total_documents = db.query(Document).filter(Document.is_deleted == False).count()
    
    # Calculate abnormal sugar readings
    sugar_abnormal = db.query(SugarReading).filter(
        (
            (SugarReading.reading_type == "fasting") & (SugarReading.reading_value >= 100)
        ) | (
            (SugarReading.reading_type != "fasting") & (SugarReading.reading_value >= 140)
        )
    ).count()
    
    # Calculate abnormal BP readings
    bp_abnormal = db.query(BloodPressureReading).filter(
        (BloodPressureReading.systolic >= 120) | (BloodPressureReading.diastolic >= 80)
    ).count()
    
    abnormal_vitals_count = sugar_abnormal + bp_abnormal
    
    # Fetch recent audit logs for activities feed
    recent_logs = db.query(AuditLog).order_by(AuditLog.timestamp.desc()).limit(10).all()
    recent_activities = [AuditLogResponse.model_validate(log) for log in recent_logs]
    
    return {
        "total_patients": total_patients,
        "visits_today": visits_today,
        "total_documents": total_documents,
        "abnormal_vitals_count": abnormal_vitals_count,
        "recent_activities": recent_activities
    }
