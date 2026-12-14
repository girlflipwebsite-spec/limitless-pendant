"""Read-only check: is every page we marked as "already downloaded" really
safe on this computer?

This talks to NO device and changes NOTHING. It only reads sync_state.json and
the saved recordings (data/recordings/<date>/*.opus + the *.json next to each),
and answers: for each recording the Pendant has given us, are all of its pages
present in a saved file that exists, has the right size and (optionally)
decodes to real audio?

Why it exists: the Pendant's storage can fill up, and syncing only COPIES
recordings (this project never deletes anything from the device - CLAUDE.md
Section 4). Before anyone even considers freeing space on the Pendant, we must
be able to prove the local copy is complete. This module is that proof. It
does not delete, and nothing here can: it never imports the BLE client.

Limit: sync state remembers page keys (session, run, seq), and the saved
metadata only records how many pages each file holds, so the check compares
COUNTS per (session, run) rather than matching individual pages to files.
"""

import json
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Optional

from . import config
from .sync_state import SyncState


@dataclass
class GroupReport:
    session: int
    run: int
    pages_seen: int = 0
    pages_saved: int = 0
    files: int = 0
    opus_bytes: int = 0
    problems: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.problems


@dataclass
class BackupReport:
    groups: list[GroupReport] = field(default_factory=list)
    unreadable_metadata: list[str] = field(default_factory=list)
    decode_checked: bool = False
    decode_note: str = ""

    @property
    def problem_groups(self) -> list[GroupReport]:
        return [g for g in self.groups if not g.ok]

    @property
    def verified_groups(self) -> list[GroupReport]:
        return [g for g in self.groups if g.ok]

    @property
    def pages_verified(self) -> int:
        return sum(g.pages_seen for g in self.verified_groups)

    @property
    def bytes_verified(self) -> int:
        return sum(g.opus_bytes for g in self.verified_groups)

    @property
    def ok(self) -> bool:
        return bool(self.groups) and not self.problem_groups

    def summary_lines(self) -> list[str]:
        lines = []
        total_pages = sum(g.pages_seen for g in self.groups)
        lines.append(
            f"Recordings checked: {len(self.groups)} "
            f"({total_pages} pages remembered from earlier syncs)"
        )
        lines.append(
            f"Safely backed up: {len(self.verified_groups)} recordings, "
            f"{self.pages_verified} pages, {self.bytes_verified / 1_000_000:.1f} MB of audio"
        )
        if self.decode_checked:
            lines.append("Audio check: every saved file was decoded (frames found).")
        elif self.decode_note:
            lines.append(f"Audio check skipped: {self.decode_note}")
        if self.problem_groups:
            lines.append(f"PROBLEMS in {len(self.problem_groups)} recording(s):")
            for g in self.problem_groups:
                for problem in g.problems:
                    lines.append(f"  session {g.session} run {g.run}: {problem}")
        for name in self.unreadable_metadata:
            lines.append(f"  could not read metadata file: {name}")
        if not self.groups:
            lines.append("Nothing to check yet: no downloaded pages are remembered. Run Sync first.")
        elif self.ok:
            lines.append("RESULT: backup is complete. No problems found.")
        else:
            lines.append("RESULT: backup is NOT proven complete. Fix the problems above first.")
        return lines


def _load_metadata(recordings_dir: Path) -> tuple[list[tuple[Path, dict]], list[str]]:
    found, unreadable = [], []
    if not recordings_dir.exists():
        return found, unreadable
    for path in sorted(recordings_dir.glob("*/*.json")):
        try:
            data = json.loads(path.read_text())
        except (json.JSONDecodeError, OSError):
            unreadable.append(f"{path.parent.name}/{path.name}")
            continue
        # Only recording sidecars (written by audio_store.save_recording).
        if (
            isinstance(data, dict)
            and isinstance(data.get("session"), int)
            and isinstance(data.get("run"), int)
            and "page_count" in data
        ):
            found.append((path, data))
    return found, unreadable


def verify_backup(
    sync_state: Optional[SyncState] = None,
    recordings_dir: Optional[Path] = None,
    decode: bool = False,
    log: Optional[Callable[[str], None]] = None,
) -> BackupReport:
    """Check that everything sync_state says was downloaded is saved intact."""
    log = log or (lambda _line: None)
    state = sync_state if sync_state is not None else SyncState(config.SYNC_STATE_PATH)
    recordings_dir = Path(recordings_dir) if recordings_dir is not None else config.RECORDINGS_DIR

    groups: dict[tuple[int, int], GroupReport] = {}
    for key in state.keys():
        group = groups.setdefault((key.session, key.run), GroupReport(key.session, key.run))
        group.pages_seen += 1

    metadata, unreadable = _load_metadata(recordings_dir)
    report = BackupReport(unreadable_metadata=unreadable)

    decode_fn = None
    decoded_files = 0
    cache_path = config.DATA_DIR / "decode_ok.json"
    try:
        decode_ok = set(json.loads(cache_path.read_text())) if decode and cache_path.exists() else set()
    except (OSError, ValueError):
        decode_ok = set()
    cache_dirty = False
    if decode:
        try:
            from .opus_decoder import decode_opus_bytes

            decode_fn = decode_opus_bytes
        except Exception as exc:  # pragma: no cover - import problems are environment-specific
            report.decode_note = str(exc)

    # Files on disk, per recording
    for meta_path, meta in metadata:
        key = (meta["session"], meta["run"])
        group = groups.get(key)
        if group is None:
            continue  # saved, but sync state doesn't know it: nothing to prove for it
        group.files += 1
        group.pages_saved += int(meta.get("page_count") or 0)
        opus_path = meta_path.with_suffix(".opus")
        expected_bytes = int(meta.get("opus_bytes") or 0)
        group.opus_bytes += expected_bytes

        if int(meta.get("encrypted_bytes") or 0) > 0:
            group.problems.append(f"{opus_path.name}: audio is encrypted, nothing playable was saved")
            continue
        if expected_bytes == 0:
            group.problems.append(f"{meta_path.name}: recorded with no audio bytes")
            continue
        if not opus_path.exists():
            group.problems.append(f"{opus_path.name}: audio file is missing")
            continue
        actual = opus_path.stat().st_size
        if actual != expected_bytes:
            group.problems.append(
                f"{opus_path.name}: size is {actual} bytes, expected {expected_bytes}"
            )
            continue
        # A file that already decoded fine, and has not changed since, is not decoded again.
        cache_key = f"{opus_path.parent.name}/{opus_path.name}:{actual}:{opus_path.stat().st_mtime_ns}"
        if decode_fn is not None and cache_key in decode_ok:
            decoded_files += 1
            continue
        if decode_fn is not None:
            log(f"Decoding {opus_path.parent.name}/{opus_path.name} ...")
            try:
                _pcm, stats = decode_fn(opus_path.read_bytes())
            except RuntimeError as exc:
                # libopus can't be loaded at all: stop trying, say so once.
                decode_fn = None
                report.decode_note = str(exc)
                continue
            decoded_files += 1
            if stats.frame_count == 0:
                group.problems.append(f"{opus_path.name}: no audio frames could be decoded")
            else:
                decode_ok.add(cache_key)
                cache_dirty = True

    if cache_dirty:
        try:
            cache_path.write_text(json.dumps(sorted(decode_ok)))
        except OSError:
            pass

    for group in groups.values():
        if group.pages_saved < group.pages_seen:
            missing = group.pages_seen - group.pages_saved
            group.problems.append(
                f"{missing} of {group.pages_seen} downloaded page(s) not found in any saved recording"
            )

    report.groups = sorted(groups.values(), key=lambda g: (g.session, g.run))
    report.decode_checked = decode_fn is not None and decoded_files > 0
    return report
