import pytest
from app.core.security import create_access_token

def get_auth_headers(client, email="admin@epr.com"):
    # Since admin is seeded, we can just use the seeded admin or generate a token directly
    token = create_access_token(subject="seeded-id-or-query-from-db")
    # Let's do a real login request to get token
    response = client.post(
        "/api/v1/auth/login",
        json={"email": email, "password": "admin123"},
    )
    assert response.status_code == 200
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}

def test_dashboard_summary_requires_auth(client):
    response = client.get("/api/v1/dashboard/summary")
    assert response.status_code == 401

def test_dashboard_summary_success(client, db):
    headers = get_auth_headers(client)
    response = client.get("/api/v1/dashboard/summary", headers=headers)
    assert response.status_code == 200
    data = response.json()
    assert "total_patients" in data
    assert "visits_today" in data
    assert "total_documents" in data
    assert "abnormal_vitals_count" in data
    assert "recent_activities" in data

def test_audit_logs_rbac_enforcement(client, db):
    # Create a normal doctor user
    from app.models.user import User
    from app.core.security import hash_password
    doctor_user = User(
        email="doctor@epr.com",
        hashed_password=hash_password("doc123"),
        full_name="Dr. Smith",
        role="doctor",
        is_active=True,
    )
    db.add(doctor_user)
    db.commit()

    # Login as doctor
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "doctor@epr.com", "password": "doc123"},
    )
    assert response.status_code == 200
    doctor_token = response.json()["access_token"]
    doctor_headers = {"Authorization": f"Bearer {doctor_token}"}

    # Doctor trying to access audit logs should get 403 Forbidden
    response = client.get("/api/v1/audit-logs", headers=doctor_headers)
    assert response.status_code == 403

    # Super Admin trying to access audit logs should succeed
    admin_headers = get_auth_headers(client)
    response = client.get("/api/v1/audit-logs", headers=admin_headers)
    assert response.status_code == 200
    data = response.json()
    assert "items" in data
    assert "total" in data
