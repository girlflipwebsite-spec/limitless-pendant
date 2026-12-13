"""Cloud upload: send locally saved recordings to the Rememo AI server.

Upload is strictly additive and never touches the Pendant: it reads files that
`sync` already saved under data/recordings/ and POSTs them to the server's
/v1/ingest endpoints. Failures never undo or fail a local sync. Uses only the
standard library, so the Mac needs no new packages.

Config (never committed): REMEMO_API_URL and REMEMO_API_KEY environment
variables, or data/rememo_config.json written by `pendant login`.
"""

from __future__ import annotations

import json
import os
import time
import urllib.error
import urllib.request
import uuid
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

from . import config

CONFIG_FILENAME = "rememo_config.json"
STATE_FILENAME = "upload_state.json"
MAX_ATTEMPTS = 5
BACKOFF_SECONDS = (2, 5, 15, 30)


class UploadError(Exception):
    """One recording could not be uploaded (message is safe to show)."""


@dataclass
class UploadConfig:
    api_url: str
    api_key: str
    since: str | None = None  # YYYY-MM-DD: only recordings from this day on are uploaded


def config_path() -> Path:
    return config.DATA_DIR / CONFIG_FILENAME


def state_path() -> Path:
    return config.DATA_DIR / STATE_FILENAME


def load_config() -> UploadConfig | None:
    url = os.environ.get("REMEMO_API_URL", "").strip()
    key = os.environ.get("REMEMO_API_KEY", "").strip()
    path = config_path()
    data: dict = {}
    if path.exists():
        try:
            data = json.loads(path.read_text())
        except (json.JSONDecodeError, OSError):
            data = {}
        url = url or str(data.get("api_url", "")).strip()
        key = key or str(data.get("api_key", "")).strip()
    if not url or not key:
        return None
    since = str(data.get("upload_since", "")).strip() or None
    return UploadConfig(api_url=url.rstrip("/"), api_key=key, since=since)


def save_config(api_url: str, api_key: str, since: str | None = None) -> None:
    path = config_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    body = {"api_url": api_url.rstrip("/"), "api_key": api_key}
    if since:
        body["upload_since"] = since
    path.write_text(json.dumps(body, indent=2))
    try:
        path.chmod(0o600)
    except OSError:
        pass


# ---------------------------------------------------------------- HTTP

def _request(cfg: UploadConfig, method: str, path: str, body: bytes | None = None,
             content_type: str | None = None, timeout: float = 120.0):
    headers = {"X-API-Key": cfg.api_key, "Accept": "application/json"}
    if content_type:
        headers["Content-Type"] = content_type
    req = urllib.request.Request(cfg.api_url + path, data=body, method=method, headers=headers)
    return urllib.request.urlopen(req, timeout=timeout)  # noqa: S310 - user-configured URL


def _call_json(cfg: UploadConfig, method: str, path: str, *, json_body=None, raw=None,
               content_type=None, sleep: Callable[[float], None] = time.sleep):
    """Call the API with retries for network errors, 5xx and 429. Returns parsed JSON.
    Raises UploadError for anything not worth retrying (4xx) or after the last attempt."""
    if json_body is not None:
        raw = json.dumps(json_body).encode()
        content_type = "application/json"
    last = "unknown error"
    for attempt in range(MAX_ATTEMPTS):
        retry_after = None
        try:
            with _request(cfg, method, path, raw, content_type) as resp:
                return json.loads(resp.read() or b"{}")
        except urllib.error.HTTPError as exc:
            text = exc.read().decode("utf-8", "replace")[:300]
            if exc.code == 429 or exc.code >= 500:
                last = f"server returned {exc.code}"
                try:
                    retry_after = float(exc.headers.get("Retry-After") or 0) or None
                except ValueError:
                    retry_after = None
            elif exc.code in (401, 403):
                raise UploadError("the server rejected the API key (run `pendant login` again)") from None
            else:
                raise UploadError(f"server returned {exc.code}: {text}") from None
        except (urllib.error.URLError, TimeoutError, ConnectionError, OSError) as exc:
            last = f"network error: {getattr(exc, 'reason', exc)}"
        if attempt < MAX_ATTEMPTS - 1:
            sleep(retry_after if retry_after else BACKOFF_SECONDS[min(attempt, len(BACKOFF_SECONDS) - 1)])
    raise UploadError(f"gave up after {MAX_ATTEMPTS} tries ({last})")


MAX_METADATA_BYTES = 500_000  # the server rejects a form part over 1 MB


def _multipart(metadata: dict, audio: bytes) -> tuple[bytes, str]:
    # Very long recordings have huge chunk lists. The server does not need them
    # (it finds the audio frames itself), so drop them rather than fail the upload.
    if len(json.dumps(metadata)) > MAX_METADATA_BYTES:
        metadata = {**metadata, "chunk_offsets": []}
    boundary = uuid.uuid4().hex
    parts = [
        f'--{boundary}\r\nContent-Disposition: form-data; name="metadata"\r\n\r\n'.encode(),
        json.dumps(metadata).encode(),
        f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="audio"; '
        f'filename="audio.opus"\r\nContent-Type: application/octet-stream\r\n\r\n'.encode(),
        audio,
        f"\r\n--{boundary}--\r\n".encode(),
    ]
    return b"".join(parts), f"multipart/form-data; boundary={boundary}"


# ---------------------------------------------------------------- state

class UploadState:
    """data/upload_state.json: which local recordings are already on the server."""

    def __init__(self, path: Path | None = None):
        self.path = path or state_path()
        self.uploaded: dict[str, dict] = {}
        self.last_run_iso: str | None = None
        self.last_error: str | None = None
        if self.path.exists():
            try:
                data = json.loads(self.path.read_text())
                self.uploaded = dict(data.get("uploaded", {}))
                self.last_run_iso = data.get("last_run_iso")
                self.last_error = data.get("last_error")
            except (json.JSONDecodeError, OSError):
                pass

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.path.write_text(json.dumps(
            {"uploaded": self.uploaded, "last_run_iso": self.last_run_iso,
             "last_error": self.last_error}, indent=2))


# ---------------------------------------------------------------- local recordings

@dataclass
class LocalRecording:
    key: str  # path relative to the recordings dir, e.g. 2026-12-01/090000_s1r1.opus
    opus_path: Path
    metadata: dict


def list_local_recordings(recordings_dir: Path | None = None) -> list[LocalRecording]:
    base = recordings_dir or config.RECORDINGS_DIR
    found = []
    for opus in sorted(base.glob("*/*.opus")):
        meta_path = opus.with_suffix(".json")
        try:
            meta = json.loads(meta_path.read_text()) if meta_path.exists() else {}
        except (json.JSONDecodeError, OSError):
            meta = {}
        found.append(LocalRecording(opus.relative_to(base).as_posix(), opus, meta))
    return found


def page_seqs_for(meta: dict) -> list[int]:
    """Real page seqs when the sidecar has them; otherwise the same synthetic negative
    seqs the server's seed command uses, so older recordings upload exactly once."""
    seqs = meta.get("page_seqs")
    if seqs:
        return [int(s) for s in seqs]
    pages = max(int(meta.get("page_count") or 1), 1)
    seed_id = int(meta["recording_start_ms"]) % 1_000_000_000
    return [-(seed_id + i + 1) for i in range(pages)]


def _device_id() -> str:
    try:
        return config.get_pendant_address()
    except Exception:  # noqa: BLE001 - no saved address is fine for upload
        return "mac-tool"


# ---------------------------------------------------------------- upload

@dataclass
class UploadResult:
    uploaded: int = 0
    already_on_server: int = 0
    skipped: list[tuple[str, str]] = field(default_factory=list)
    failed: list[tuple[str, str]] = field(default_factory=list)
    already_done: int = 0
    before_since: int = 0

    def summary(self) -> str:
        bits = [f"{self.uploaded} uploaded"]
        if self.already_on_server:
            bits.append(f"{self.already_on_server} already on the server")
        if self.already_done:
            bits.append(f"{self.already_done} done before")
        if self.before_since:
            bits.append(f"{self.before_since} older than the start date, left alone")
        if self.skipped:
            bits.append(f"{len(self.skipped)} skipped")
        if self.failed:
            bits.append(f"{len(self.failed)} FAILED")
        return ", ".join(bits)


def upload_pending(cfg: UploadConfig, log: Callable[[str], None] = print, *,
                   recordings_dir: Path | None = None, state: UploadState | None = None,
                   sleep: Callable[[float], None] = time.sleep,
                   since: str | None = None, limit: int | None = None,
                   only: str | None = None) -> UploadResult:
    """since: only recordings from that day (YYYY-MM-DD) on. limit: stop after this many
    successful uploads (newest first when limit is set), for small test runs."""
    state = state or UploadState()
    result = UploadResult()
    device = _device_id()
    since = None if only else (since or cfg.since)
    recs = list_local_recordings(recordings_dir)
    if only:  # an explicit file name always wins over the start date
        recs = [r for r in recs if only in r.key]
    if limit is not None:
        recs = recs[::-1]
    for rec in recs:
        if rec.key in state.uploaded:
            result.already_done += 1
            continue
        if since and rec.key[:10] < since:
            result.before_since += 1
            continue
        if limit is not None and result.uploaded + result.already_on_server >= limit:
            break
        meta = rec.metadata
        start_ms = meta.get("recording_start_ms")
        if not start_ms:
            result.skipped.append((rec.key, "no synced timestamp"))
            continue
        if meta.get("encrypted_bytes"):
            result.skipped.append((rec.key, "encrypted audio"))
            continue
        try:
            seqs = page_seqs_for(meta)
            pages = [{"session": int(meta["session"]), "run": int(meta["run"]), "seq": s}
                     for s in seqs]
            check = _call_json(cfg, "POST", "/v1/ingest/check",
                               json_body={"device_mac": device, "pages": pages}, sleep=sleep)
            if not check.get("unknown"):
                state.uploaded[rec.key] = {"recording_id": None, "on_server_already": True}
                result.already_on_server += 1
                log(f"already on the server: {rec.key}")
                state.save()
                continue
            body, ctype = _multipart({
                "device_mac": device, "session": int(meta["session"]), "run": int(meta["run"]),
                "page_seqs": seqs, "first_absolute_timestamp_ms": int(start_ms),
                "chunk_offsets": meta.get("chunks", []),
            }, rec.opus_path.read_bytes())
            resp = _call_json(cfg, "POST", "/v1/ingest/recordings", raw=body,
                              content_type=ctype, sleep=sleep)
            state.uploaded[rec.key] = {"recording_id": resp.get("recording_id"),
                                       "duplicate": bool(resp.get("duplicate"))}
            result.uploaded += 1
            log(f"uploaded: {rec.key}")
            state.save()
        except (UploadError, KeyError, ValueError, OSError) as exc:
            msg = str(exc) or exc.__class__.__name__
            result.failed.append((rec.key, msg))
            log(f"[upload failed] {rec.key}: {msg}")
            if "API key" in msg:  # no point trying the rest
                break
    state.last_run_iso = time.strftime("%Y-%m-%dT%H:%M:%S")
    state.last_error = result.failed[-1][1] if result.failed else None
    state.save()
    return result


def pending_recordings(recordings_dir: Path | None = None, state: UploadState | None = None) -> list[LocalRecording]:
    """Saved recordings not yet in the cloud (respecting the saved start date)."""
    state = state or UploadState()
    cfg = load_config()
    since = cfg.since if cfg else None
    return [r for r in list_local_recordings(recordings_dir)
            if r.key not in state.uploaded and not (since and r.key[:10] < since)]


def status_lines(recordings_dir: Path | None = None, state: UploadState | None = None) -> list[str]:
    state = state or UploadState()
    local = list_local_recordings(recordings_dir)
    cfg = load_config()
    since = cfg.since if cfg else None
    pending = [r for r in local if r.key not in state.uploaded and not (since and r.key[:10] < since)]
    lines = [f"Recordings saved locally: {len(local)}",
             f"Uploaded to the cloud:    {len(state.uploaded)}",
             f"Waiting to upload:        {len(pending)}"]
    if since:
        lines.append(f"Only uploading recordings from {since} on")
    if state.last_run_iso:
        lines.append(f"Last upload run:          {state.last_run_iso}")
    if state.last_error:
        lines.append(f"Last error:               {state.last_error}")
    if load_config() is None:
        lines.append("Cloud upload is not set up. Run: python -m pendant.cli login")
    return lines


def safe_upload_after_sync(log: Callable[[str], None]) -> UploadResult | None:
    """Called after a successful sync. Never raises: a failed upload must not fail the sync."""
    cfg = load_config()
    if cfg is None:
        return None
    try:
        log("")
        log("Uploading to the cloud...")
        result = upload_pending(cfg, log)
        log(f"Cloud upload: {result.summary()}")
        return result
    except Exception as exc:  # noqa: BLE001
        log(f"[upload failed] {exc}. Your recordings are safe locally; "
            "run `python -m pendant.cli upload` to retry.")
        return None
