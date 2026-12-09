"""Speech to text with faster-whisper, reusing pendant/transcribe.py."""

import os
import tempfile
from dataclasses import dataclass

from app.core.config import get_settings


@dataclass
class Segment:
    start_ms: int
    end_ms: int
    text: str


def transcribe_wav_bytes(wav: bytes) -> list[Segment]:
    from pendant import transcribe

    settings = get_settings()
    # pendant.transcribe reads its language from this variable ("auto" = detect).
    os.environ["PENDANT_LANGUAGE"] = settings.whisper_language
    with tempfile.NamedTemporaryFile(suffix=".wav") as f:
        f.write(wav)
        f.flush()
        segments = transcribe.transcribe_wav(f.name, model_size=settings.whisper_model)
    return [
        Segment(int(s.start_sec * 1000), int(s.end_sec * 1000), s.text)
        for s in segments
        if s.text.strip()
    ]
