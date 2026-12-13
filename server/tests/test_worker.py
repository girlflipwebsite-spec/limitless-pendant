import io
import wave

from app.core.storage import get_storage
from app.db.session import db_session
from app.models import Recording, TranscriptSegment
from app.services import transcription
from tests.conftest import make_opus, upload


def test_pipeline_makes_wav_ogg_and_segments(client, auth):
    rec_id = upload(client, auth, frames=100).json()["recording_id"]  # ~2 s of tone
    with db_session() as db:
        rec = db.get(Recording, rec_id)
        assert rec.status == "ready" and rec.attempts == 1
        assert 1000 < rec.duration_ms < 3000
        storage = get_storage()
        with wave.open(io.BytesIO(storage.get_bytes(rec.wav_key))) as w:
            assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (16000, 1, 2)
        assert storage.get_bytes(rec.ogg_key)[:4] == b"OggS"
        segs = db.query(TranscriptSegment).filter_by(recording_id=rec_id).all()
        assert [(s.start_ms, s.end_ms) for s in segs] == [(0, 1000), (1000, 2000)]


def test_undecodable_audio_fails_permanently(client, auth, monkeypatch):
    from app.services import audio_codec

    monkeypatch.setattr(audio_codec, "decode_raw_opus", lambda raw: b"")
    rec_id = upload(client, auth).json()["recording_id"]
    with db_session() as db:
        rec = db.get(Recording, rec_id)
        assert rec.status == "failed" and "No audio frames" in rec.error
    got = client.get(f"/v1/lifelogs/{rec_id}", headers=auth).json()["data"]["lifelog"]
    assert got["status"] == "failed" and "error" in got  # visible to the user


def test_retryable_error_requeues_then_fails_on_last_attempt(client, auth, monkeypatch):
    from app.core.config import get_settings
    from app.services.processing import process_recording

    def boom(wav):
        raise RuntimeError("model unavailable")

    monkeypatch.setattr(transcription, "transcribe_wav_bytes", boom)
    monkeypatch.setenv("JOB_MAX_RETRIES", "2")
    get_settings.cache_clear()
    rec_id = upload(client, auth).json()["recording_id"]  # attempt 1 ran inline and failed
    with db_session() as db:
        rec = db.get(Recording, rec_id)
        assert rec.status == "queued" and rec.attempts == 1 and "model unavailable" in rec.error
        try:
            process_recording(db, get_storage(), rec_id)  # attempt 2 = last
        except RuntimeError:
            pass
        db.expire_all()
        rec = db.get(Recording, rec_id)
        assert rec.status == "failed" and rec.attempts == 2


def test_reprocessing_a_ready_recording_is_a_noop(client, auth, fake_transcribe):
    from app.services.processing import process_recording

    rec_id = upload(client, auth).json()["recording_id"]
    with db_session() as db:
        process_recording(db, get_storage(), rec_id)
    assert len(fake_transcribe) == 1


def test_synthetic_audio_helper_decodes():
    from app.services.audio_codec import decode_raw_opus

    assert len(decode_raw_opus(make_opus(50))) > 16000  # more than half a second of PCM


def test_reprocess_redoes_transcripts(client, auth, fake_transcribe):
    from app.cli import reprocess

    upload(client, auth)
    assert len(fake_transcribe) == 1
    assert reprocess() == 1
    assert len(fake_transcribe) == 2  # ran again, inline
    with db_session() as db:
        assert db.query(Recording).one().status == "ready"
