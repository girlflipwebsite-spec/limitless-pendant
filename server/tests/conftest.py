import json
import math
import struct

import pytest
from fastapi.testclient import TestClient

import app.models  # noqa: F401  (registers the tables)
from app.core import ratelimit, storage
from app.core.config import get_settings
from app.db import session as db_session
from app.db.base import Base
from app.services import transcription


@pytest.fixture
def env(tmp_path, monkeypatch):
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{tmp_path / 'test.db'}")
    monkeypatch.setenv("QUEUE_MODE", "inline")
    monkeypatch.setenv("STORAGE_BACKEND", "local")
    monkeypatch.setenv("LOCAL_STORAGE_DIR", str(tmp_path / "storage"))
    monkeypatch.setenv("SECRET_KEY", "test-secret-key-that-is-long-enough-for-hs256")
    monkeypatch.setenv("PUBLIC_BASE_URL", "http://testserver")
    get_settings.cache_clear()
    db_session.reset_engine()
    storage.set_storage(None)
    ratelimit.set_limiter(None)
    Base.metadata.create_all(db_session.get_engine())
    yield
    db_session.reset_engine()
    storage.set_storage(None)
    ratelimit.set_limiter(None)
    get_settings.cache_clear()


@pytest.fixture
def fake_transcribe(monkeypatch):
    """Replace the Whisper model: two fixed segments per recording."""
    calls = []

    def fake(wav: bytes):
        calls.append(len(wav))
        return [
            transcription.Segment(0, 1000, "hello from the test"),
            transcription.Segment(1000, 2000, "second sentence here"),
        ]

    monkeypatch.setattr(transcription, "transcribe_wav_bytes", fake)
    return calls


@pytest.fixture
def client(env, fake_transcribe):
    from app.main import create_app

    return TestClient(create_app())


def register(client, email="a@example.com", password="password-123"):
    r = client.post("/v1/auth/register", json={"email": email, "password": password})
    assert r.status_code == 201, r.text
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


@pytest.fixture
def auth(client):
    return register(client)


@pytest.fixture
def auth2(client):
    return register(client, "b@example.com")


def make_opus(frames: int = 100) -> bytes:
    """Real Opus frames from a sine tone, concatenated with no framing, which
    is exactly what the Pendant produces (same approach as tests/test_opus_decoder.py)."""
    import opuslib

    encoder = opuslib.Encoder(16000, 1, "audio")
    out = []
    for i in range(frames):
        samples = [
            int(3000 * math.sin(2 * math.pi * 440 * (i * 320 + n) / 16000)) for n in range(320)
        ]
        out.append(encoder.encode(struct.pack("<320h", *samples), 320))
    return b"".join(out)


def upload(
    client, auth, *, session=1, run=1, seqs=(0, 1, 2), ts=1_767_225_600_000, mac="AA:BB", frames=100
):
    meta = {
        "device_mac": mac,
        "session": session,
        "run": run,
        "page_seqs": list(seqs),
        "first_absolute_timestamp_ms": ts,
        "chunk_offsets": [],
    }
    return client.post(
        "/v1/ingest/recordings",
        headers=auth,
        data={"metadata": json.dumps(meta)},
        files={"audio": ("raw.opus", make_opus(frames), "application/octet-stream")},
    )
