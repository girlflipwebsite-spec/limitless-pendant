"""Opus decoding helpers. Frame handling is reused unchanged from
pendant/opus_decoder.py (validated against real Pendant recordings)."""

import io
import subprocess
import wave

SAMPLE_RATE = 16000
BYTES_PER_MS = SAMPLE_RATE * 2 // 1000  # 16 kHz, 16-bit mono


def decode_raw_opus(opus: bytes) -> bytes:
    from pendant.opus_decoder import decode_opus_bytes

    pcm, _stats = decode_opus_bytes(opus)
    return pcm


def pcm_to_wav_bytes(pcm: bytes) -> bytes:
    buf = io.BytesIO()
    with wave.open(buf, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(pcm)
    return buf.getvalue()


def wav_bytes_to_pcm(data: bytes) -> bytes:
    with wave.open(io.BytesIO(data), "rb") as w:
        return w.readframes(w.getnframes())


def pcm_to_ogg_bytes(pcm: bytes) -> bytes:
    """Encode 16 kHz mono PCM to Ogg Opus with ffmpeg."""
    proc = subprocess.run(
        [
            "ffmpeg",
            "-hide_banner",
            "-loglevel",
            "error",
            "-f",
            "s16le",
            "-ar",
            str(SAMPLE_RATE),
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
            "pipe:1",
        ],
        input=pcm,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0 or not proc.stdout:
        raise RuntimeError(f"ffmpeg failed: {proc.stderr.decode(errors='replace')[:500]}")
    return proc.stdout
