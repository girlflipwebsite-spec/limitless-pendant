"""Pack the newest sync --capture fixture (plus the newest logs) into one zip
the client can send back. Refuses when the capture is not privacy-filtered or
captured nothing, because then the zip would hold either the client's whole
audio history or nothing useful. See pendant/capture.py."""

from __future__ import annotations

import json
import shutil
import tempfile
from datetime import datetime
from pathlib import Path
from typing import Optional

from . import config

LOGS_TO_INCLUDE = 3


class PackError(Exception):
    """A plain-English reason the capture cannot be packed."""


def newest_fixture(fixtures_dir: Path) -> Optional[Path]:
    if not fixtures_dir.exists():
        return None
    candidates = [d for d in fixtures_dir.iterdir() if d.is_dir() and (d / "notifications.jsonl").exists()]
    return max(candidates, key=lambda d: d.name, default=None)  # names are timestamps


def check_fixture(fixture: Path, allow_unfiltered: bool = False) -> dict:
    """Return the capture's meta.json, or raise PackError if it must not be sent."""
    meta_path = fixture / "meta.json"
    if not meta_path.exists():
        raise PackError(
            f"{fixture.name} has no meta.json, so the capture did not finish. "
            "Please run the capture again."
        )
    meta = json.loads(meta_path.read_text())
    if meta.get("pages_captured", 0) == 0:
        raise PackError(
            "The capture contains no new recording. Did the Pendant record the test "
            "while the phone's Bluetooth was off? Please redo the recording and capture."
        )
    if not meta.get("filtered_to_new_pages_only", False) and not allow_unfiltered:
        raise PackError(
            "This capture is NOT filtered, so it may contain everything stored on the "
            "Pendant, including private conversations. NOT packing it. Run a normal sync "
            "first, then make the test recording, then capture again."
        )
    return meta


def pack(
    out_dir: Path,
    fixtures_dir: Optional[Path] = None,
    logs_dir: Optional[Path] = None,
    allow_unfiltered: bool = False,
    now: Optional[datetime] = None,
) -> Path:
    fixtures_dir = fixtures_dir if fixtures_dir is not None else config.FIXTURES_DIR
    logs_dir = logs_dir if logs_dir is not None else config.LOGS_DIR

    fixture = newest_fixture(fixtures_dir)
    if fixture is None:
        raise PackError("No capture found yet. Run the capture step first.")
    check_fixture(fixture, allow_unfiltered)

    out_dir.mkdir(parents=True, exist_ok=True)
    stamp = (now or datetime.now()).strftime("%Y%m%d_%H%M%S")
    base = out_dir / f"rememo-test-A-{stamp}"

    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp) / "rememo-test-A"
        shutil.copytree(fixture, stage / "fixtures" / fixture.name)
        (stage / "logs").mkdir(parents=True)
        logs = sorted(logs_dir.glob("*.log"), key=lambda p: p.stat().st_mtime, reverse=True)
        for log in logs[:LOGS_TO_INCLUDE]:
            shutil.copy2(log, stage / "logs" / log.name)
        archive = shutil.make_archive(str(base), "zip", root_dir=tmp, base_dir="rememo-test-A")
    return Path(archive)
