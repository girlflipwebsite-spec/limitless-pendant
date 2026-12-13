from tests.conftest import register


def test_register_login_refresh(client):
    r = client.post(
        "/v1/auth/register", json={"email": "u@example.com", "password": "password-123"}
    )
    assert r.status_code == 201
    assert {"access_token", "refresh_token"} <= set(r.json())

    ok = client.post("/v1/auth/login", json={"email": "U@example.com", "password": "password-123"})
    assert ok.status_code == 200  # email is case-insensitive
    refreshed = client.post("/v1/auth/refresh", json={"refresh_token": ok.json()["refresh_token"]})
    assert refreshed.status_code == 200


def test_duplicate_email_and_bad_password(client):
    register(client)
    dup = client.post(
        "/v1/auth/register", json={"email": "a@example.com", "password": "password-123"}
    )
    assert dup.status_code == 409
    bad = client.post(
        "/v1/auth/login", json={"email": "a@example.com", "password": "wrong-password"}
    )
    assert bad.status_code == 401
    unknown = client.post(
        "/v1/auth/login", json={"email": "x@example.com", "password": "password-123"}
    )
    assert unknown.status_code == 401
    assert unknown.json()["message"] == bad.json()["message"]  # no account enumeration


def test_short_password_rejected(client):
    r = client.post("/v1/auth/register", json={"email": "u@example.com", "password": "short"})
    assert r.status_code == 422


def test_tokens_are_not_interchangeable(client):
    pair = client.post(
        "/v1/auth/register", json={"email": "u@example.com", "password": "password-123"}
    ).json()
    as_access = client.get(
        "/v1/lifelogs", headers={"Authorization": f"Bearer {pair['refresh_token']}"}
    )
    assert as_access.status_code == 401
    as_refresh = client.post("/v1/auth/refresh", json={"refresh_token": pair["access_token"]})
    assert as_refresh.status_code == 401


def test_protected_routes_need_credentials(client):
    assert client.get("/v1/lifelogs").status_code == 401
    assert client.get("/v1/lifelogs", headers={"Authorization": "Bearer nope"}).status_code == 401
    assert client.get("/v1/health").status_code == 200
    assert client.get("/health").status_code == 200
