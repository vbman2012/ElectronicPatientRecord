def test_default_admin_login(client):
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "refresh_token" in data
    assert data["token_type"] == "bearer"


def test_invalid_login(client):
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "wrongpassword"}
    )
    assert response.status_code == 401
    assert response.json()["detail"] == "Incorrect email or password"


def test_get_me(client):
    # Log in
    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    token = login_response.json()["access_token"]
    
    # Get profile
    response = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"}
    )
    assert response.status_code == 200
    user_data = response.json()
    assert user_data["email"] == "admin@epr.com"
    assert user_data["role"] == "super_admin"


def test_token_refresh(client):
    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    refresh_token = login_response.json()["refresh_token"]
    
    # Refresh token
    response = client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": refresh_token}
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "refresh_token" in data


def test_create_user_rbac(client):
    # Log in as admin
    login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "admin@epr.com", "password": "admin123"}
    )
    admin_token = login_response.json()["access_token"]
    
    # Create doctor user
    response = client.post(
        "/api/v1/users",
        json={
            "email": "doctor@epr.com",
            "password": "doctorpassword123",
            "full_name": "Dr. John Doe",
            "role": "doctor"
        },
        headers={"Authorization": f"Bearer {admin_token}"}
    )
    assert response.status_code == 200
    user_data = response.json()
    assert user_data["email"] == "doctor@epr.com"
    assert user_data["role"] == "doctor"
    
    # Log in as the doctor
    doc_login_response = client.post(
        "/api/v1/auth/login",
        json={"email": "doctor@epr.com", "password": "doctorpassword123"}
    )
    assert doc_login_response.status_code == 200
    doc_token = doc_login_response.json()["access_token"]
    
    # Doctor tries to create another user -> should fail (403 Forbidden)
    forbidden_response = client.post(
        "/api/v1/users",
        json={
            "email": "nurse@epr.com",
            "password": "nursepassword123",
            "full_name": "Nurse Jane",
            "role": "nurse"
        },
        headers={"Authorization": f"Bearer {doc_token}"}
    )
    assert forbidden_response.status_code == 403
