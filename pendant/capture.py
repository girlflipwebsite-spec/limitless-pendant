"""Read-only capture of a real sync, for use as a test fixture.

`pendant sync --capture` records every raw BLE notification received during a
sync to data/fixtures/<YYYYMMDD_HHMMSS>/ so the exact same byte stream can be
replayed later (pendant/replay.py, the server tests, the mobile spike) with no
Pendant. Capturing sends NOTHING to the device and changes nothing about what
sync sends: it only listens to what already arrives.

PRIVACY - read this: DownloadFlashPages returns EVERYTHING stored on the
device, not just your latest recording. To stop a "test" capture from silently
containing the owner's whole audio history, pages that were already
downloaded in an earlier sync (per sync_state.json) are NOT written. So: run a
normal sync first, then make the scripted test recording, then capture. If no
earlier sync exists, nothing can be filtered and the capture will contain
everything on the device (a loud warning is printed).

Files written per capture:
    notifications.jsonl  {"t_ms": <ms since first command>, "hex": "<raw bytes>"}
    commands.jsonl       {"t_ms": ..., "type": "<allowlisted command name>", "notifications_before": N}
    meta.json            tool/python/bleak versions, MTU, page counts. No MAC address.
    recordings/          the recordings decoded from the captured pages
    expected.json        what a fresh replay must produce (see summarize_recordings)
"""

from __future__ import annotations

import hashlib
import json
import os
import sys
import time
from datetime import datetime
from pathlib import Path
from typing import Callable, Optional

from . import __version__, config
from .audio_store import DownloadedPage, Recording, RecordingAssembler, save_recording
from .protocol import PendantProtocol
from .sync_state import PageKey


def capture_enabled() -> bool:
    """True when PENDANT_CAPTURE=1 (how the launcher and the web GUI opt in)."""
    return os.environ.get("PENDANT_CAPTURE", "").strip().lower() in ("1", "true", "yes")


def assemble_recordings(pages: list[DownloadedPage]) -> tuple[list[Recording], dict]:
    """Group pages into recordings exactly as a sync from empty state would:
    the first occurrence of each (session, run, seq) counts, repeats are
    "already seen". Returns (recordings, page counts)."""
    seen: set[PageKey] = set()
    assembler = RecordingAssembler()
    counts = {"pages_received": 0, "pages_new": 0, "pages_already_seen": 0}
    for page in pages:
        counts["pages_received"] += 1
        if page.key in seen:
            counts["pages_already_seen"] += 1
            continue
        seen.add(page.key)
        counts["pages_new"] += 1
        assembler.add_page(page)
    return assembler.finish(), counts


def summarize_recordings(recordings: list[Recording], counts: dict) -> dict:
    """The expected.json shape (same keys the mobile spike's tests read)."""
    return {
        **counts,
        "recordings": [
            {
                "session": r.session,
                "run": r.run,
                "first_absolute_timestamp_ms": r.first_absolute_timestamp_ms,
                "page_count": r.page_count,
                "opus_bytes": len(r.opus_data),
                "encrypted_bytes": r.encrypted_bytes,
                "sha256": hashlib.sha256(bytes(r.opus_data)).hexdigest(),
            }
            for r in recordings
        ],
    }


def compare_with_expected(actual: dict, expected: dict) -> list[str]:
    """Human-readable differences between two summaries (empty = identical)."""
    diffs = []
    for key in ("pages_received", "pages_new", "pages_already_seen"):
        if key in expected and expected[key] != actual.get(key):
            diffs.append(f"{key}: expected {expected[key]}, got {actual.get(key)}")
    exp, act = expected.get("recordings", []), actual.get("recordings", [])
    if len(exp) != len(act):
        diffs.append(f"recording count: expected {len(exp)}, got {len(act)}")
    for i, (e, a) in enumerate(zip(exp, act)):
        for k, v in e.items():
            if a.get(k) != v:
                diffs.append(f"recording {i} {k}: expected {v}, got {a.get(k)}")
    return diffs


class CaptureRecorder:
    """Listens to the raw notification stream; never writes to the device."""

    def __init__(
        self,
        is_new_page: Callable[[PageKey], bool],
        log: Callable[[str], None] = print,
        root: Optional[Path] = None,
        now: Optional[datetime] = None,
        filtering: bool = True,
    ):
        root = root if root is not None else config.FIXTURES_DIR
        stamp = (now or datetime.now()).strftime("%Y%m%d_%H%M%S")
        self.dir = root / stamp
        self.dir.mkdir(parents=True, exist_ok=False)
        self._log = log
        self._is_new_page = is_new_page
        self._filtering = filtering

        self._notif = open(self.dir / "notifications.jsonl", "w", encoding="utf-8")
        self._cmds = open(self.dir / "commands.jsonl", "w", encoding="utf-8")
        self._t0: Optional[float] = None
        # A private parser so we never disturb the client's own reassembly.
        self._parser = PendantProtocol()
        self._held: dict[int, list[tuple[int, str]]] = {}
        self.kept_keys: set[PageKey] = set()
        self.pages_skipped = 0
        self.notifications_written = 0
        self.firmware: Optional[str] = None
        self._failed = False

    # -- time -----------------------------------------------------------------
    def _t_ms(self) -> int:
        # t=0 is the first command sent (that is when a replay starts too).
        if self._t0 is None:
            return 0
        return int((time.monotonic() - self._t0) * 1000)

    # -- hooks called by PendantClient ---------------------------------------
    def record_command(self, cmd_type: str) -> None:
        try:
            if self._t0 is None:
                self._t0 = time.monotonic()
            # notifications_before is the exact ordering boundary: timestamps
            # have 1 ms resolution, so a reply and the next command can tie.
            self._cmds.write(
                json.dumps(
                    {
                        "t_ms": self._t_ms(),
                        "type": cmd_type,
                        "notifications_before": self.notifications_written,
                    }
                )
                + "\n"
            )
            self._cmds.flush()
        except Exception as exc:  # capture must never break a sync
            self._fail(exc)

    def record_notification(self, data: bytes) -> None:
        try:
            t_ms = self._t_ms()
            raw = bytes(data)
            index, seq, total = self._peek_envelope(raw)
            self._held.setdefault(index, []).append((t_ms, raw.hex()))
            payload = self._parser.parse_ble_message(raw)
            if payload is None:
                return  # waiting for the rest of this message
            fragments = self._held.pop(index, [])
            self._decide(payload, fragments)
        except Exception as exc:
            self._fail(exc)

    # -- internals ------------------------------------------------------------
    def _peek_envelope(self, raw: bytes) -> tuple[int, int, int]:
        from .proto_loader import pb

        env = pb.BLEMessageFromPendantToNative()
        env.ParseFromString(raw)
        return env.index, env.ble_fragment_seq, env.num_fragments

    def _decide(self, payload: bytes, fragments: list[tuple[int, str]]) -> None:
        resp = self._parser.parse_response(payload)
        if resp["type"] == "device_info" and resp.get("firmware_version"):
            self.firmware = resp["firmware_version"]
        if resp["type"] == "storage_buffer" and self._filtering:
            key = PageKey(resp["session"], resp["run"], resp["seq"])
            if not self._is_new_page(key):
                self.pages_skipped += 1
                return  # already downloaded before: do not write its audio
            self.kept_keys.add(key)
        for t_ms, hex_str in fragments:
            self._notif.write(json.dumps({"t_ms": t_ms, "hex": hex_str}) + "\n")
            self.notifications_written += 1
        self._notif.flush()

    def _fail(self, exc: Exception) -> None:
        if not self._failed:
            self._failed = True
            self._log(f"  [warn] capture error (sync continues unaffected): {exc}")

    # -- finish ---------------------------------------------------------------
    def finish(self, pages: list[DownloadedPage], mtu: Optional[int]) -> dict:
        """Close the files, decode the captured pages and write meta.json,
        recordings/ and expected.json. Returns the expected summary."""
        self._notif.close()
        self._cmds.close()

        if self._filtering:
            pages = [p for p in pages if p.key in self.kept_keys]
        recordings, counts = assemble_recordings(pages)
        rec_dir = self.dir / "recordings"
        for rec in recordings:
            if rec.has_plaintext_audio:
                save_recording(rec, base_dir=rec_dir)
        expected = summarize_recordings(recordings, counts)
        (self.dir / "expected.json").write_text(json.dumps(expected, indent=2) + "\n")

        try:
            from importlib.metadata import version

            bleak_version = version("bleak")
        except Exception:
            bleak_version = None
        meta = {
            "tool_version": __version__,
            "firmware": self.firmware,
            "firmware_note": None
            if self.firmware
            else "not recorded: sync sends no get_device_info, and capture never sends extra commands",
            "mtu": mtu,
            "pages_captured": counts["pages_received"],
            "pages_skipped_already_downloaded": self.pages_skipped,
            "filtered_to_new_pages_only": self._filtering,
            "notifications": self.notifications_written,
            "python": sys.version.split()[0],
            "bleak": bleak_version,
            "created_iso": datetime.now().isoformat(timespec="seconds"),
        }
        (self.dir / "meta.json").write_text(json.dumps(meta, indent=2) + "\n")
        return expected

    def close_quietly(self) -> None:
        for fh in (self._notif, self._cmds):
            try:
                fh.close()
            except Exception:
                pass


def start_capture(client, sync_state, log: Callable[[str], None]) -> CaptureRecorder:
    """Create a recorder, attach it to `client`, and print the privacy notice."""
    never_synced = len(sync_state) == 0
    recorder = CaptureRecorder(is_new_page=lambda key: sync_state.is_new(key), log=log)
    client.capture = recorder
    log(f"Capturing this sync to {recorder.dir} (listening only, nothing extra is sent).")
    if never_synced:
        log("")
        log("!! WARNING: no earlier sync was found, so this capture will contain EVERYTHING")
        log("!! stored on the Pendant, including any private conversations. Only share it")
        log("!! if you are happy for that to be seen. Better: run a normal sync first, make")
        log("!! the scripted test recording, then capture.")
        log("")
    else:
        log("Pages downloaded in earlier syncs are NOT written to the capture (privacy).")
    return recorder
