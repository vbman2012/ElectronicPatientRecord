import io
from datetime import date

def test_document_upload_and_download_flow(client):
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
            "full_name": "Jane Smith",
            "gender": "female",
            "date_of_birth": "1992-07-30"
        },
        headers=headers
    )
    patient_id = patient_response.json()["id"]

    # 3. Upload document (multipart/form-data)
    dummy_file = io.BytesIO(b"dummy pdf medical report bytes")
    dummy_file.name = "lab_results_cbc.pdf"
    
    upload_data = {
        "file_name": "CBC Blood Test Report",
        "category": "lab_result",
        "document_date": "2026-06-15",
        "issuing_authority": "City Clinical Laboratory",
        "notes": "Hemoglobin normal",
        "tags": "cbc,blood,lab"
    }
    
    upload_response = client.post(
        f"/api/v1/patients/{patient_id}/documents",
        data=upload_data,
        files={"file": ("lab_results_cbc.pdf", dummy_file, "application/pdf")},
        headers=headers
    )
    assert upload_response.status_code == 200
    doc_data = upload_response.json()
    assert doc_data["file_name"] == "CBC Blood Test Report"
    assert doc_data["category"] == "lab_result"
    doc_id = doc_data["id"]

    # 4. List documents
    list_docs_response = client.get(
        f"/api/v1/patients/{patient_id}/documents",
        headers=headers
    )
    assert list_docs_response.status_code == 200
    docs = list_docs_response.json()
    assert len(docs) == 1
    assert docs[0]["id"] == doc_id

    # 5. Download document
    download_response = client.get(
        f"/api/v1/patients/{patient_id}/documents/{doc_id}/download",
        headers=headers
    )
    assert download_response.status_code == 200
    assert download_response.content == b"dummy pdf medical report bytes"
    assert download_response.headers["content-type"] == "application/pdf"

    # 6. Verify timeline aggregates document
    timeline_response = client.get(
        f"/api/v1/patients/{patient_id}/timeline",
        headers=headers
    )
    assert timeline_response.status_code == 200
    timeline = timeline_response.json()
    assert len(timeline) == 1
    assert timeline[0]["event_type"] == "document"
    assert "CBC Blood Test Report" in timeline[0]["title"]

    # 7. Delete document
    delete_response = client.delete(
        f"/api/v1/patients/{patient_id}/documents/{doc_id}",
        headers=headers
    )
    assert delete_response.status_code == 200

    # 8. Verify deletion download fails
    download_after_delete = client.get(
        f"/api/v1/patients/{patient_id}/documents/{doc_id}/download",
        headers=headers
    )
    assert download_after_delete.status_code == 404
