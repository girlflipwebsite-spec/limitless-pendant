"""Automatic syncing for the Mac app, and the guarded "free Pendant storage".

Settings live in data/auto_settings.json. Everything defaults to OFF.

Auto-delete is the only destructive option. It never runs by itself unless
the owner turned it on by typing ERASE in the app, and even then every
check in erase_pages.py still applies (full backup verified, first-page
proof, only pages already downloaded). On top of that it only runs right
after a sync that finished cleanly and, when cloud upload is set up, only
when nothing is still waiting to be uploaded.
"""

import asyncio
import json
import threading
import time
from datetime import datetime
from pathlib import Path
from typing import Callable, Optional

from . import config

DEFAULTS = {
    "auto_sync": False,
    "interval_min": 30,
    "auto_delete": False,
    "auto_delete_enabled_at": None,
}
MIN_INTERVAL = 5


def settings_path() -> Path:
    return config.DATA_DIR / "auto_settings.json"


def load_settings() -> dict:
    out = dict(DEFAULTS)
    try:
        data = json.loads(settings_path().read_text(encoding="utf-8"))
        for key in DEFAULTS:
            if key in data:
                out[key] = data[key]
    except (OSError, ValueError):
        pass
    try:
        out["interval_min"] = max(MIN_INTERVAL, int(out["interval_min"]))
    except (TypeError, ValueError):
        out["interval_min"] = DEFAULTS["interval_min"]
    return out


def save_settings(settings: dict) -> None:
    config.DATA_DIR.mkdir(parents=True, exist_ok=True)
    settings_path().write_text(json.dumps(settings, indent=2), encoding="utf-8")


def update_settings(*, auto_sync: bool, interval_min: int, auto_delete: bool, confirm: str = "") -> dict:
    """Apply new settings. Turning auto_delete ON requires confirm == ERASE."""
    from .protocol import ERASE_CONFIRMATION

    current = load_settings()
    if auto_delete and not current["auto_delete"]:
        if confirm.strip() != ERASE_CONFIRMATION:
            raise ValueError(f"To turn on automatic deleting, type {ERASE_CONFIRMATION} in the box.")
        current["auto_delete_enabled_at"] = datetime.now().isoformat(timespec="seconds")
    if not auto_delete:
        current["auto_delete_enabled_at"] = None
    current["auto_sync"] = bool(auto_sync)
    current["auto_delete"] = bool(auto_delete)
    current["interval_min"] = max(MIN_INTERVAL, int(interval_min))
    save_settings(current)
    return current


# --- the checks done before an automatic delete -------------------------------

def auto_delete_blockers(sync_summary: dict) -> list[str]:
    """Reasons not to auto-delete right now (empty list = go ahead)."""
    blockers = []
    if sync_summary.get("any_encrypted"):
        blockers.append("some recordings are encrypted")
    up = sync_summary.get("upload_failed")
    if up:
        blockers.append(f"{up} recording(s) failed to upload")
    from . import uploader

    if uploader.load_config() is None:
        blockers.append("cloud upload is not set up")
    else:
        waiting = len(uploader.pending_recordings())
        if waiting:
            blockers.append(f"{waiting} recording(s) are not uploaded to the cloud yet")
    return blockers


# --- scheduler -----------------------------------------------------------------

RETRY_SEC = 300


class AutoRunner:
    """Background loop: every interval_min minutes start a sync (and, if the
    owner approved it, a guarded delete). `start_sync` / `start_free` are
    callables returning a Job-like object we can wait on."""

    def __init__(self, run_cycle: Callable[[dict], None], tick_sec: float = 20.0):
        self.run_cycle = run_cycle
        self.tick_sec = tick_sec
        self.last_run: Optional[float] = None
        self.last_message = "Not run yet."
        self.retry_soon = False  # set by the cycle when the Pendant simply was not in range
        self._stop = threading.Event()
        self._thread: Optional[threading.Thread] = None

    def start(self) -> None:
        if self._thread and self._thread.is_alive():
            return
        self._thread = threading.Thread(target=self._loop, daemon=True)
        self._thread.start()

    def stop(self) -> None:
        self._stop.set()

    def next_run_in(self, settings: dict) -> Optional[float]:
        if not settings["auto_sync"]:
            return None
        if self.last_run is None:
            return 0.0
        return max(0.0, self.last_run + settings["interval_min"] * 60 - time.time())

    def _loop(self) -> None:
        while not self._stop.wait(self.tick_sec):
            settings = load_settings()
            if self.next_run_in(settings) == 0.0:
                self.last_run = time.time()
                self.retry_soon = False
                try:
                    self.run_cycle(settings)
                    if self.retry_soon:
                        # Pendant out of range: look again in RETRY_SEC instead of waiting a full interval.
                        self.last_run = time.time() - settings["interval_min"] * 60 + RETRY_SEC
                except Exception as exc:  # never let the loop die
                    self.last_message = f"Automatic run failed: {exc}"
