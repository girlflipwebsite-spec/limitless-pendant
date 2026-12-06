"""Freeing a full Pendant: delete its OLDEST pages, a few at a time, but only
when this computer provably holds everything that is on the device.

This is the only place that deletes anything from a Pendant. Safeguards:
  - The caller must pass the typed confirmation word (see cli free-storage).
  - Every page on the device must be remembered in sync state AND every
    recording must have passed the backup check (with audio decoded). The only
    thing allowed to fail is a recording that holds no audio bytes at all.
  - The first run may delete exactly ONE page. It writes erase_proof.json
    recording what the device did; larger batches refuse without a successful
    proof.
  - Only pages BELOW the number of pages remembered as downloaded may be
    deleted. (Device page numbers only ever grow, and a full download covers
    0..N-1, so pages numbered N or higher are newer and NOT backed up. A Pendant
    that starts recording again as soon as it has free space writes exactly
    there.)
  - After EVERY deleted page the status is read back: the oldest page number
    must have advanced by exactly one and the newest page number must not have
    gone down, otherwise it stops at once. (Free pages are not checked: a
    Pendant that records again refills a freed page at once.)
  - The device is read back after the first page and then every CHECK_EVERY
    pages (every page when deleting fewer than that). Pages are deleted by
    index, one at a time, always below the backed-up range, so even a stop a
    few pages late can only ever have removed backed-up pages.
  - At most MAX_BATCH pages per run. ClearPendantStorage is never used.
"""

import asyncio
import json
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Callable, Optional

from .backup_check import BackupReport
from .protocol import ERASE_CONFIRMATION
from .sync_state import SyncState

MAX_BATCH = 100_000
CHECK_EVERY = 10
SETTLE_TIMEOUT_SEC = 15.0
NO_AUDIO_PROBLEM = "recorded with no audio bytes"


@dataclass
class EraseResult:
    deleted: int = 0
    stopped_reason: str = ""
    before: Optional[dict] = None
    after: Optional[dict] = None
    problems: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.problems and not self.stopped_reason


def empty_page_count(report: BackupReport) -> int:
    """Pages in recordings whose ONLY problem is holding no audio bytes."""
    return sum(
        g.pages_seen
        for g in report.problem_groups
        if all(NO_AUDIO_PROBLEM in p for p in g.problems)
    )


def check_preconditions(
    report: BackupReport,
    sync_state: SyncState,
    device_pages: Optional[dict],
    count: int,
    proof: Optional[dict],
) -> list[str]:
    """Reasons NOT to delete. Empty list means every precondition holds."""
    problems: list[str] = []
    if device_pages is None:
        return ["Could not read the Pendant's storage numbers."]
    used = int(device_pages["newest"]) - int(device_pages["oldest"])
    if used <= 0:
        problems.append("The Pendant holds no pages: nothing to delete.")
    if count < 1:
        problems.append("Number of pages to delete must be at least 1.")
    if count > MAX_BATCH:
        problems.append(f"At most {MAX_BATCH} pages per run.")
    if count > used > 0:
        problems.append(f"Asked to delete {count} pages but the Pendant only holds {used}.")

    if not report.groups:
        problems.append("Nothing is backed up yet.")
    if not report.decode_checked:
        problems.append("The audio check did not run (it needs libopus), so the backup is not proven.")
    unsafe = [
        g for g in report.problem_groups if any(NO_AUDIO_PROBLEM not in p for p in g.problems)
    ]
    if unsafe:
        g = unsafe[0]
        problems.append(
            f"{len(unsafe)} recording(s) failed the backup check, e.g. session {g.session} run "
            f"{g.run}: {g.problems[0]}"
        )
    backed_up = len(sync_state)
    if used > 0 and int(device_pages["oldest"]) + count > backed_up:
        problems.append(
            f"Deleting {count} page(s) from the oldest page ({device_pages['oldest']}) would reach "
            f"page {int(device_pages['oldest']) + count - 1}, but only pages below {backed_up} are "
            f"remembered as downloaded. Newer pages are not backed up. Run Sync first."
        )

    if count > 1:
        if not proof or not proof.get("ok"):
            problems.append(
                "Delete exactly ONE page first (--delete 1) and let it succeed before deleting more."
            )
    return problems


STATUS_RETRIES = 4
STATUS_RETRY_WAIT_SEC = 3.0


async def _status_pages(client) -> Optional[dict]:
    return (await client.get_status()).get("storage_pages")


async def _status_pages_patiently(client, log: Callable[[str], None]) -> Optional[dict]:
    """Like _status_pages, but a status request the device never answers is
    retried a few times (the device can be busy right after a burst of
    deletes). Returns None if it still does not answer."""
    for attempt in range(1, STATUS_RETRIES + 1):
        try:
            return await _status_pages(client)
        except asyncio.TimeoutError:
            log(f"  [warn] the Pendant did not answer a status request (try {attempt} of {STATUS_RETRIES})")
            await asyncio.sleep(STATUS_RETRY_WAIT_SEC)
    return None


async def delete_oldest_pages(
    client,
    count: Optional[int],
    *,
    report: BackupReport,
    sync_state: SyncState,
    proof_path: Path,
    log: Callable[[str], None] = print,
    settle_timeout: float = SETTLE_TIMEOUT_SEC,
    check_every: int = CHECK_EVERY,
) -> EraseResult:
    """Delete `count` pages starting from the device's oldest page, checking
    the device as described in the module note. `count=None` means every
    page that is already backed up (up to the remembered-download count)."""
    result = EraseResult()
    proof = _read_proof(proof_path)
    before = await _status_pages_patiently(client, log)
    result.before = before
    if count is None:
        count = max(0, len(sync_state) - int(before["oldest"])) if before else 0
        count = min(count, MAX_BATCH)

    result.problems = check_preconditions(report, sync_state, before, count, proof)
    if result.problems:
        return result

    start_oldest, start_newest = before["oldest"], before["newest"]
    log(
        f"Deleting {count} page(s) from the Pendant, oldest first "
        f"(device page {start_oldest} onward). Checking the device after every page."
    )

    after = before
    started = asyncio.get_event_loop().time()
    for done in range(count):
        index = start_oldest + done
        await client.delete_page(index, ERASE_CONFIRMATION)
        sent = done + 1
        if sent != count and sent % check_every != 0 and count > check_every:
            result.deleted += 1
            continue

        expected_oldest = start_oldest + sent
        after = None
        deadline = asyncio.get_event_loop().time() + settle_timeout
        while True:
            after = await _status_pages_patiently(client, log)
            if after is None:
                break
            if after["oldest"] >= expected_oldest:
                break
            if asyncio.get_event_loop().time() > deadline:
                break
            await asyncio.sleep(0.5)

        if after is None:
            result.deleted = sent
            result.stopped_reason = (
                f"the Pendant stopped answering after page {index} was sent for deletion "
                f"(about {sent} sent). Nothing else was deleted. Check the Pendant is close and awake, "
                f"run `status` to see where it is, then run this again: it continues from the oldest page."
            )
            break
        result.after = after
        if after["oldest"] != expected_oldest:
            result.stopped_reason = (
                f"after deleting page {index} the Pendant's oldest page was "
                f"{after['oldest']}, expected {expected_oldest}. Stopped."
            )
            break
        if after["newest"] < start_newest:
            result.stopped_reason = (
                f"after deleting page {index} the newest page number went DOWN from "
                f"{start_newest} to {after['newest']}: page numbers may be shifting. Stopped."
            )
            result.deleted += 1
            break
        result.deleted += 1
        if sent % 500 == 0 or sent == count:
            elapsed = asyncio.get_event_loop().time() - started
            left = (count - sent) * elapsed / sent
            log(f"  ...{sent} of {count} deleted, oldest page now {after['oldest']}, about {left / 60:.0f} min left")

    if count == 1:
        _write_proof(proof_path, before, result)
    log(f"Deleted {result.deleted} page(s). Pendant now: {result.after}")
    return result


def _read_proof(path: Path) -> Optional[dict]:
    try:
        data = json.loads(Path(path).read_text())
    except (OSError, json.JSONDecodeError):
        return None
    return data if isinstance(data, dict) else None


def _write_proof(path: Path, before: dict, result: EraseResult) -> None:
    after = result.after or {}
    ok = result.deleted == 1 and not result.stopped_reason and bool(after) and (
        after.get("oldest") == before["oldest"] + 1
    )
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    Path(path).write_text(
        json.dumps(
            {
                "ok": ok,
                "when": datetime.now().isoformat(),
                "before": before,
                "after": after,
                "oldest_advanced": bool(after) and after.get("oldest") == before["oldest"] + 1,
                "stopped_reason": result.stopped_reason,
            },
            indent=2,
        )
    )
