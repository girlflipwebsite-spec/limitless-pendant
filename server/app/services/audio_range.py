"""Build one continuous audio file for a time window from ready recordings."""

import subprocess
import tempfile
import wave
from collections.abc import Iterator
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.storage import Storage
from app.models import Recording, User
from app.models.recording import STATUS_READY
from app.services import audio_codec
from app.services.errors import NotFound

GAP_SECONDS = 1  # clips are joined back to back with a short fixed silence


def overlapping(db: Session, user: User, start_ms: int, end_ms: int) -> list[Recording]:
    """Ready recordings overlapping [start_ms, end_ms), oldest first.
    The SQL window is widened by 6 h so a long recording that began earlier is
    still considered; exact overlap is checked in Python."""
    ts = Recording.first_absolute_timestamp_ms
    rows = db.scalars(
        select(Recording)
        .where(
            Recording.user_id == user.id,
            Recording.status == STATUS_READY,
            ts < end_ms,
            ts > start_ms - 6 * 3600 * 1000,
        )
        .order_by(ts.asc())
    )
    return [r for r in rows if r.first_absolute_timestamp_ms + r.duration_ms > start_ms]


def pcm_chunks(
    storage: Storage, recordings: list[Recording], start_ms: int, end_ms: int
) -> Iterator[bytes]:
    silence = bytes(audio_codec.SAMPLE_RATE * 2 * GAP_SECONDS)
    first = True
    for rec in recordings:
        pcm = audio_codec.wav_bytes_to_pcm(storage.get_bytes(rec.wav_key))
        lo = max(start_ms - rec.first_absolute_timestamp_ms, 0) * audio_codec.BYTES_PER_MS
        hi = (
            min(end_ms - rec.first_absolute_timestamp_ms, rec.duration_ms)
            * audio_codec.BYTES_PER_MS
        )
        piece = pcm[lo - lo % 2 : hi - hi % 2]
        if not piece:
            continue
        if not first:
            yield silence
        first = False
        yield piece


def build_audio_file(
    db: Session, storage: Storage, user: User, start_ms: int, end_ms: int, fmt: str, out: Path
) -> None:
    """Write the window to `out` as 'wav' or 'ogg'. Raises NotFound if no audio."""
    recs = overlapping(db, user, start_ms, end_ms)
    chunks = pcm_chunks(storage, recs, start_ms, end_ms)
    first = next(chunks, None)
    if first is None:
        raise NotFound("No audio in this time range")

    def all_chunks() -> Iterator[bytes]:
        yield first
        yield from chunks

    if fmt == "wav":
        with wave.open(str(out), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(audio_codec.SAMPLE_RATE)
            for c in all_chunks():
                w.writeframes(c)
        return
    proc = subprocess.Popen(
        [
            "ffmpeg",
            "-hide_banner",
            "-loglevel",
            "error",
            "-y",
            "-f",
            "s16le",
            "-ar",
            str(audio_codec.SAMPLE_RATE),
            "-ac",
            "1",
            "-i",
            "pipe:0",
            "-c:a",
            "libopus",
            "-b:a",
            "24k",
            "-f",
            "ogg",
            str(out),
        ],
        stdin=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    assert proc.stdin is not None
    try:
        for c in all_chunks():
            proc.stdin.write(c)
    finally:
        proc.stdin.close()
    err = proc.stderr.read().decode(errors="replace") if proc.stderr else ""
    if proc.wait() != 0:
        raise RuntimeError(f"ffmpeg failed: {err[:500]}")


def temp_path(suffix: str) -> Path:
    f = tempfile.NamedTemporaryFile(suffix=suffix, delete=False)
    f.close()
    return Path(f.name)
