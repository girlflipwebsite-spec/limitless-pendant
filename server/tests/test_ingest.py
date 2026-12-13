from tests.conftest import upload


def test_upload_processes_recording(client, auth):
    r = upload(client, auth)
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "queued" and not body["duplicate"]

    got = client.get(f"/v1/lifelogs/{body['recording_id']}", headers=auth).json()["data"]["lifelog"]
    assert got["status"] == "ready"  # inline queue ran the worker
    assert got["durationMs"] > 0
    assert got["contents"][1]["content"] == "hello from the test"


def test_upload_is_idempotent(client, auth, fake_transcribe):
    first = upload(client, auth).json()
    again = upload(client, auth).json()
    assert again["duplicate"] is True and again["recording_id"] == first["recording_id"]
    assert len(fake_transcribe) == 1  # processed once
    listing = client.get("/v1/lifelogs", headers=auth).json()
    assert listing["meta"]["lifelogs"]["count"] == 1


def test_partial_overlap_is_a_conflict(client, auth):
    upload(client, auth, seqs=(0, 1, 2))
    r = upload(client, auth, seqs=(2, 3, 4))
    assert r.status_code == 409
    assert r.json()["known_seqs"] == [2]
    # sending only the unknown pages works
    assert upload(client, auth, seqs=(3, 4)).json()["duplicate"] is False


def test_check_returns_only_unknown_pages(client, auth):
    pages = [{"session": 1, "run": 1, "seq": s} for s in range(5)]
    before = client.post(
        "/v1/ingest/check", headers=auth, json={"device_mac": "AA:BB", "pages": pages}
    )
    assert len(before.json()["unknown"]) == 5
    upload(client, auth, seqs=(0, 1, 2))
    after = client.post(
        "/v1/ingest/check", headers=auth, json={"device_mac": "AA:BB", "pages": pages}
    )
    assert [p["seq"] for p in after.json()["unknown"]] == [3, 4]
    other = client.post(
        "/v1/ingest/check", headers=auth, json={"device_mac": "CC:DD", "pages": pages}
    )
    assert len(other.json()["unknown"]) == 5  # page keys are per device


def test_same_pages_for_two_users_are_independent(client, auth, auth2):
    a = upload(client, auth).json()
    b = upload(client, auth2).json()
    assert a["recording_id"] != b["recording_id"] and not b["duplicate"]


def test_bad_uploads(client, auth):
    import json as _json

    no_seqs = client.post(
        "/v1/ingest/recordings",
        headers=auth,
        data={
            "metadata": _json.dumps(
                {
                    "device_mac": "x",
                    "session": 1,
                    "run": 1,
                    "page_seqs": [],
                    "first_absolute_timestamp_ms": 1,
                }
            )
        },
        files={"audio": ("a", b"x")},
    )
    assert no_seqs.status_code == 400
    garbage = client.post(
        "/v1/ingest/recordings",
        headers=auth,
        data={"metadata": "not json"},
        files={"audio": ("a", b"x")},
    )
    assert garbage.status_code == 400
    assert (
        client.post(
            "/v1/ingest/recordings", data={"metadata": "{}"}, files={"audio": ("a", b"x")}
        ).status_code
        == 401
    )
