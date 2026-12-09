"""The worker pipeline: raw opus -> WAV + Ogg Opus -> transcript -> ready."""

import logging
from datetime import UTC, datetime

from sqlalchemy import delete
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.storage import Storage
from app.models import Recording, TranscriptSegment
from app.models.recording import STATUS_FAILED, STATUS_PROCESSING, STATUS_QUEUED, STATUS_READY
from app.services import audio_codec, transcription

log = logging.getLogger(__name__)


class PermanentFailure(Exception):
    """Retrying will not help (for example no decodable audio)."""


def process_recording(db: Session, storage: Storage, recording_id: str) -> None:
    """Run the pipeline once. Raises on a retryable error after recording it.

    Status: queued -> processing -> ready. On error the row keeps the message;
    it goes back to queued while retries remain and to failed on the last
    attempt or on a permanent failure.
    """
    rec = db.get(Recording, recording_id)
    if rec is None:
        return
    if rec.status == STATUS_READY:
        return  # idempotent: a duplicate job does nothing
    rec.status = STATUS_PROCESSING
    rec.attempts += 1
    rec.error = None
    db.commit()

    try:
        raw = storage.get_bytes(rec.opus_key)
        pcm = audio_codec.decode_raw_opus(raw)
        if not pcm:
            raise PermanentFailure("No audio frames could be decoded from this recording")
        wav = audio_codec.pcm_to_wav_bytes(pcm)
        ogg = audio_codec.pcm_to_ogg_bytes(pcm)
        base = f"{rec.user_id}/recordings/{rec.id}"
        storage.put_bytes(f"{base}/audio.wav", wav, "audio/wav")
        storage.put_bytes(f"{base}/audio.ogg", ogg, "audio/ogg")
        segments = transcription.transcribe_wav_bytes(wav)

        db.execute(delete(TranscriptSegment).where(TranscriptSegment.recording_id == rec.id))
        for seg in segments:
            db.add(
                TranscriptSegment(
                    recording_id=rec.id, start_ms=seg.start_ms, end_ms=seg.end_ms, text=seg.text
                )
            )
        rec.wav_key = f"{base}/audio.wav"
        rec.ogg_key = f"{base}/audio.ogg"
        rec.duration_ms = len(pcm) // audio_codec.BYTES_PER_MS
        rec.status = STATUS_READY
        rec.updated_at = datetime.now(UTC)
        db.commit()
    except PermanentFailure as exc:
        db.rollback()
        rec = db.get(Recording, recording_id)
        rec.status = STATUS_FAILED
        rec.error = str(exc)
        db.commit()
    except Exception as exc:
        db.rollback()
        rec = db.get(Recording, recording_id)
        last = rec.attempts >= get_settings().job_max_retries
        rec.status = STATUS_FAILED if last else STATUS_QUEUED
        rec.error = f"{type(exc).__name__}: {exc}"[:2000]
        db.commit()
        log.exception("processing %s failed (attempt %s)", recording_id, rec.attempts)
        raise
