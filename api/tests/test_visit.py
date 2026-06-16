from datetime import datetime, timezone

def test_visit_and_timeline_flow(client):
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
            "full_name": "John Smith",
            "gender": "male",
            "date_of_birth": "1985-11-22"
        },
        headers=headers
    )
    patient_id = patient_response.json()["id"]

    # 3. Create clinic visit
    visit_data = {
        "date": datetime.now(timezone.utc).isoformat(),
        "symptoms": "High fever and persistent cough",
        "diagnosis": "Severe influenza",
        "treatment": "Rest, hydration, and antipyretics",
        "prescription": "Paracetamol 500mg tid",
        "notes": "Follow up in 5 days"
    }
    create_visit_response = client.post(
        f"/api/v1/patients/{patient_id}/visits",
        json=visit_data,
        headers=headers
    )
    assert create_visit_response.status_code == 200
    v_data = create_visit_response.json()
    assert v_data["diagnosis"] == "Severe influenza"
    visit_id = v_data["id"]

    # 4. Get patient timeline (should aggregate the visit)
    timeline_response = client.get(
        f"/api/v1/patients/{patient_id}/timeline",
        headers=headers
    )
    assert timeline_response.status_code == 200
    timeline = timeline_response.json()
    assert len(timeline) == 1
    item = timeline[0]
    assert item["event_type"] == "visit"
    assert "influenza" in item["title"]
    assert item["details"]["symptoms"] == "High fever and persistent cough"

    # 5. List patient visits
    list_visits_response = client.get(
        f"/api/v1/patients/{patient_id}/visits",
        headers=headers
    )
    assert list_visits_response.status_code == 200
    assert len(list_visits_response.json()) == 1

    # 6. Update visit
    update_response = client.put(
        f"/api/v1/patients/{patient_id}/visits/{visit_id}",
        json={"diagnosis": "Influenza Type A", "notes": "No follow up required"},
        headers=headers
    )
    assert update_response.status_code == 200
    assert update_response.json()["diagnosis"] == "Influenza Type A"
    assert update_response.json()["notes"] == "No follow up required"

    # 7. Delete visit
    delete_response = client.delete(
        f"/api/v1/patients/{patient_id}/visits/{visit_id}",
        headers=headers
    )
    assert delete_response.status_code == 200

    # 8. Verify deletion on timeline
    timeline_after_delete = client.get(
        f"/api/v1/patients/{patient_id}/timeline",
        headers=headers
    )
    assert len(timeline_after_delete.json()) == 0
