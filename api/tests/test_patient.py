def test_patient_crud_flow(client):
    # 1. Log in as admin
    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    token = login_response.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 2. Register patient
    patient_data = {
        "full_name": "Jane Doe",
        "gender": "female",
        "date_of_birth": "1990-05-15",
        "phone": "+1234567890",
        "address": "123 Main St, Medical City",
        "blood_type": "O+",
        "allergies": "Penicillin",
        "chronic_diseases": "None",
        "notes": "First visit"
    }
    create_response = client.post(
        "/api/v1/patients",
        json=patient_data,
        headers=headers
    )
    assert create_response.status_code == 200
    p_data = create_response.json()
    assert p_data["full_name"] == "Jane Doe"
    assert "patient_id" in p_data
    assert p_data["patient_id"].startswith("MRN-")
    patient_uuid = p_data["id"]

    # 3. Get patient by ID
    get_response = client.get(
        f"/api/v1/patients/{patient_uuid}",
        headers=headers
    )
    assert get_response.status_code == 200
    assert get_response.json()["patient_id"] == p_data["patient_id"]

    # 4. Search and list patients
    list_response = client.get(
        "/api/v1/patients?search=Jane",
        headers=headers
    )
    assert list_response.status_code == 200
    list_data = list_response.json()
    assert list_data["total"] == 1
    assert len(list_data["items"]) == 1
    assert list_data["items"][0]["id"] == patient_uuid

    # 5. Update patient
    update_response = client.put(
        f"/api/v1/patients/{patient_uuid}",
        json={"full_name": "Jane Mary Doe", "phone": "+9876543210"},
        headers=headers
    )
    assert update_response.status_code == 200
    assert update_response.json()["full_name"] == "Jane Mary Doe"
    assert update_response.json()["phone"] == "+9876543210"

    # 6. Delete patient (soft delete)
    delete_response = client.delete(
        f"/api/v1/patients/{patient_uuid}",
        headers=headers
    )
    assert delete_response.status_code == 200

    # 7. Verify deletion (should return 404 for direct get, 0 total for search)
    get_after_delete = client.get(
        f"/api/v1/patients/{patient_uuid}",
        headers=headers
    )
    assert get_after_delete.status_code == 404

    list_after_delete = client.get(
        "/api/v1/patients",
        headers=headers
    )
    assert list_after_delete.status_code == 200
    assert list_after_delete.json()["total"] == 0
