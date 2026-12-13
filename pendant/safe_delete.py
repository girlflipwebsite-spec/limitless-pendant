"""How many of the Pendant's OLDEST pages may be deleted right now.

Read-only planning, no device access. A page is only counted when ALL hold:
  - the page map knows which recording it belongs to,
  - that recording is saved locally with a sidecar,
  - the recording is from BEFORE today (today's recordings are never deleted),
  - the cloud server confirms it holds every page of that recording
    (an independent check against the server, not just our own record
    of having uploaded), unless the recording has no audio at all.
The count stops at the first page that fails any rule, so the deleted
range is always an unbroken run of the oldest pages.
"""

import json
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path
from typing import Callable, Optional

from .page_index import PageIndexMap

CHUNK = 5000


@dataclass
class SafeDeletePlan:
    count: int = 0
    oldest: Optional[int] = None
    reason_stopped: str = ""
    groups_checked: int = 0
    notes: list[str] = field(default_factory=list)


def _local_groups(recordings_dir: Path) -> dict[tuple[int, int], dict]:
    groups: dict[tuple[int, int], dict] = {}
    for meta_path in sorted(recordings_dir.glob("*/*.json")):
        try:
            meta = json.loads(meta_path.read_text())
            key = (int(meta["session"]), int(meta["run"]))
        except (OSError, ValueError, KeyError, TypeError):
            continue
        day = meta_path.parent.name
        start_iso = meta.get("recording_start_iso")
        if start_iso:  # the later of the two dates is the cautious one
            day = max(day, str(start_iso)[:10])
        groups[key] = {"meta": meta, "day": day}
    return groups


def plan_safe_delete(
    page_map: PageIndexMap,
    recordings_dir: Path,
    *,
    today: Optional[date] = None,
    cloud_unknown: Optional[Callable[[int, int, list[int]], list]] = None,
    max_pages: int = 100_000,
    local_only_before: Optional[str] = None,
    progress: Optional[Callable[[str], None]] = None,
) -> SafeDeletePlan:
    """cloud_unknown(session, run, seqs) -> the pages the server does NOT have
    (empty list = server has all). None means no cloud check (only for manual use).
    local_only_before: a YYYY-MM-DD day. Recordings from BEFORE it were deliberately never
    uploaded (the saved upload start date), so for them the verified local backup is what
    counts; the cloud check applies to that day and later."""
    from .uploader import page_seqs_for

    today_s = (today or date.today()).isoformat()
    plan = SafeDeletePlan()
    indexes = page_map.indexes()
    if not indexes:
        plan.reason_stopped = "no page map yet - run Sync first"
        return plan
    plan.oldest = indexes[0]
    groups = _local_groups(recordings_dir)
    verdict: dict[tuple[int, int], str] = {}  # "" = OK, otherwise the reason

    idx = plan.oldest
    last = indexes[-1]
    while idx <= last and plan.count < max_pages:
        key = page_map.key_at(idx)
        if key is None:
            plan.reason_stopped = f"device page {idx} is not in the page map"
            break
        g = (key.session, key.run)
        if g not in verdict:
            info = groups.get(g)
            if info is None:
                verdict[g] = f"recording session {g[0]} run {g[1]} is not saved on this computer"
            elif info["day"] >= today_s:
                verdict[g] = f"recording from {info['day']} is from today (today's recordings are kept)"
            elif cloud_unknown is None or (local_only_before and info["day"] < local_only_before):
                verdict[g] = ""
            elif not info["meta"].get("opus_bytes"):
                verdict[g] = ""  # holds no audio at all, nothing to lose
            else:
                try:
                    seqs = page_seqs_for(info["meta"])
                    missing = []
                    for i in range(0, len(seqs), CHUNK):
                        missing += cloud_unknown(g[0], g[1], seqs[i:i + CHUNK])
                    plan.groups_checked += 1
                    if progress and plan.groups_checked % 100 == 0:
                        progress(f"  ...confirmed {plan.groups_checked} recordings with the cloud, "
                                 f"{plan.count} pages OK so far")
                    verdict[g] = (
                        "" if not missing
                        else f"the cloud does not have all of session {g[0]} run {g[1]} yet"
                    )
                except Exception as exc:  # noqa: BLE001 - any doubt means stop
                    verdict[g] = f"could not confirm with the cloud ({exc})"
        if verdict[g]:
            plan.reason_stopped = verdict[g]
            break
        plan.count += 1
        idx += 1
    return plan


def cloud_checker() -> Optional[Callable[[int, int, list[int]], list]]:
    """Asks the server which pages it lacks. None if cloud upload isn't set up."""
    from . import uploader

    cfg = uploader.load_config()
    if cfg is None:
        return None
    device = uploader._device_id()

    def check(session: int, run: int, seqs: list[int]) -> list:
        resp = uploader._call_json(
            cfg, "POST", "/v1/ingest/check",
            json_body={"device_mac": device,
                       "pages": [{"session": session, "run": run, "seq": s} for s in seqs]},
        )
        return resp.get("unknown") or []

    return check
