from datetime import datetime, timezone

def test_vitals_tracking_flow(client):
    # 1. Log in as admin
    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    token = login_response.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 2. Register patient
    patient_response = client.post(
        "/api/v1/patients",
        json={
            "full_name": "Mary Davis",
            "gender": "female",
            "date_of_birth": "1978-03-12"
        },
        headers=headers
    )
    patient_id = patient_response.json()["id"]

    # 3. Log Sugar reading
    sugar_data = {
        "reading_value": 145.6,
        "reading_type": "postprandial",
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "notes": "Had a heavy dessert"
    }
    log_sugar_response = client.post(
        f"/api/v1/patients/{patient_id}/sugar",
        json=sugar_data,
        headers=headers
    )
    assert log_sugar_response.status_code == 200
    sugar_reading_id = log_sugar_response.json()["id"]
    assert log_sugar_response.json()["reading_value"] == 145.6

    # 4. Log Blood Pressure reading
    bp_data = {
        "systolic": 130,
        "diastolic": 85,
        "pulse": 75,
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "notes": "Routine check"
    }
    log_bp_response = client.post(
        f"/api/v1/patients/{patient_id}/bp",
        json=bp_data,
        headers=headers
    )
    assert log_bp_response.status_code == 200
    bp_reading_id = log_bp_response.json()["id"]
    assert log_bp_response.json()["systolic"] == 130
    assert log_bp_response.json()["pulse"] == 75

    # 5. List Sugar readings
    list_sugar = client.get(f"/api/v1/patients/{patient_id}/sugar", headers=headers)
    assert len(list_sugar.json()) == 1

    # 6. List BP readings
    list_bp = client.get(f"/api/v1/patients/{patient_id}/bp", headers=headers)
    assert len(list_bp.json()) == 1

    # 7. Verify timeline aggregates both readings
    timeline_response = client.get(
        f"/api/v1/patients/{patient_id}/timeline",
        headers=headers
    )
    assert timeline_response.status_code == 200
    timeline = timeline_response.json()
    assert len(timeline) == 2 # 1 sugar reading, 1 bp reading
    event_types = [item["event_type"] for item in timeline]
    assert "sugar" in event_types
    assert "bp" in event_types

    # 8. Delete sugar reading
    delete_sugar = client.delete(
        f"/api/v1/patients/{patient_id}/sugar/{sugar_reading_id}",
        headers=headers
    )
    assert delete_sugar.status_code == 200

    # 9. Delete bp reading
    delete_bp = client.delete(
        f"/api/v1/patients/{patient_id}/bp/{bp_reading_id}",
        headers=headers
    )
    assert delete_bp.status_code == 200

    # 10. Verify deletion
    list_sugar_after = client.get(f"/api/v1/patients/{patient_id}/sugar", headers=headers)
    assert len(list_sugar_after.json()) == 0
    list_bp_after = client.get(f"/api/v1/patients/{patient_id}/bp", headers=headers)
    assert len(list_bp_after.json()) == 0
