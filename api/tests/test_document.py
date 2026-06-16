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


def test_document_scan_and_pdf_conversion(client):
    import io
    import base64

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
            "full_name": "Test Scanner Patient",
            "gender": "male",
            "date_of_birth": "1990-01-01"
        },
        headers=headers
    )
    patient_id = patient_response.json()["id"]

    # 3. Read test image from scratch directory
    img_path = "/home/uboheba/.gemini/antigravity-ide/brain/59cce1fe-6d28-4836-9459-a53d119ad1d4/scratch/test_document.png"
    with open(img_path, "rb") as f:
        img_bytes = f.read()

    # 4. Test /api/v1/patients/documents/process-scan
    process_response = client.post(
        "/api/v1/patients/documents/process-scan",
        data={"mode": "color_enhanced", "auto_crop": True, "language": "eng"},
        files={"file": ("test_document.png", io.BytesIO(img_bytes), "image/png")},
        headers=headers
    )
    assert process_response.status_code == 200
    res_data = process_response.json()
    assert "processed_image" in res_data
    assert "ocr_text" in res_data
    # Verify the OCR text found some of the text from the test image
    assert "CLINICAL" in res_data["ocr_text"] or "Jane" in res_data["ocr_text"] or "LAB" in res_data["ocr_text"]

    # 5. Test /api/v1/patients/{patient_id}/documents with save_as_pdf=True
    upload_data = {
        "file_name": "Scanned Lab Report",
        "category": "lab_result",
        "document_date": "2026-06-16",
        "notes": res_data["ocr_text"],
        "save_as_pdf": "true"
    }

    # Extract base64 image data to simulate the processed image being uploaded
    b64_data = res_data["processed_image"].split(",")[1]
    processed_img_bytes = base64.b64decode(b64_data)

    upload_response = client.post(
        f"/api/v1/patients/{patient_id}/documents",
        data=upload_data,
        files={"file": ("enhanced_document.jpg", io.BytesIO(processed_img_bytes), "image/jpeg")},
        headers=headers
    )
    assert upload_response.status_code == 200
    doc_data = upload_response.json()
    assert doc_data["file_name"] == "Scanned Lab Report.pdf"
    assert doc_data["file_type"] == "application/pdf"
    doc_id = doc_data["id"]

    # 6. Verify download returns a PDF file
    download_response = client.get(
        f"/api/v1/patients/{patient_id}/documents/{doc_id}/download",
        headers=headers
    )
    assert download_response.status_code == 200
    assert download_response.headers["content-type"] == "application/pdf"
    # PDF magic bytes are %PDF
    assert download_response.content.startswith(b"%PDF")

