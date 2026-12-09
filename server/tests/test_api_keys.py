from app.core import ratelimit
from app.core.config import get_settings


def test_api_key_lifecycle(client, auth):
    created = client.post("/v1/api-keys", headers=auth, json={"name": "chatgpt"})
    assert created.status_code == 201
    key = created.json()["key"]
    assert key.startswith("rm_")

    listed = client.get("/v1/api-keys", headers=auth).json()
    assert len(listed) == 1 and "key" not in listed[0]  # shown once only

    assert client.get("/v1/lifelogs", headers={"X-API-Key": key}).status_code == 200

    assert client.delete(f"/v1/api-keys/{created.json()['id']}", headers=auth).status_code == 204
    assert client.get("/v1/lifelogs", headers={"X-API-Key": key}).status_code == 401
    assert client.get("/v1/lifelogs", headers={"X-API-Key": "rm_wrong"}).status_code == 401


def test_key_is_stored_hashed(client, auth):
    from app.db.session import db_session
    from app.models import ApiKey

    key = client.post("/v1/api-keys", headers=auth, json={"name": "k"}).json()["key"]
    with db_session() as db:
        row = db.query(ApiKey).one()
        assert key not in (row.key_hash, row.prefix) and len(row.key_hash) == 64


def test_cannot_revoke_someone_elses_key(client, auth, auth2):
    key_id = client.post("/v1/api-keys", headers=auth, json={"name": "k"}).json()["id"]
    assert client.delete(f"/v1/api-keys/{key_id}", headers=auth2).status_code == 404


def test_rate_limit_returns_429_with_retry_after(client, auth, monkeypatch):
    monkeypatch.setenv("RATE_LIMIT_PER_MINUTE", "3")
    get_settings.cache_clear()
    ratelimit.set_limiter(None)
    codes = [client.get("/v1/lifelogs", headers=auth).status_code for _ in range(4)]
    assert codes == [200, 200, 200, 429]
    limited = client.get("/v1/lifelogs", headers=auth)
    assert limited.status_code == 429
    assert 1 <= limited.json()["retryAfter"] <= 60
    assert limited.headers["Retry-After"] == str(limited.json()["retryAfter"])
