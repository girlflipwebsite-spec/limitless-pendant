"""Dry-run plan for freeing space on a full Pendant. READ-ONLY: this module
works out which device pages are provably safe on this computer, and nothing
else. It never imports the BLE client and has no code path that sends a
delete, erase or clear command - those are not in protocol.ALLOWED_COMMANDS and
this project does not send them (CLAUDE.md Section 4).

A device page counts as "provably safe" only if ALL of these hold:
  1. the page map (pendant/page_index.py) says which saved page it was,
  2. that page is remembered in sync state as downloaded,
  3. its recording passed the backup check (pendant/backup_check.py).
Anything else is listed as blocked, with the reason. Pages that carry no audio
(for example the 46 empty pages of session 1 run 1) are never counted as safe.
"""

from dataclasses import dataclass, field
from typing import Optional

from .backup_check import BackupReport
from .page_index import PageIndexMap
from .sync_state import SyncState


@dataclass
class FreePlan:
    device_pages: Optional[dict] = None
    range_start: int = 0
    range_end: int = 0  # exclusive
    safe_indexes: list[int] = field(default_factory=list)
    blocked: dict[str, list[int]] = field(default_factory=dict)
    safe_prefix: int = 0  # consecutive safe pages starting at range_start
    notes: list[str] = field(default_factory=list)

    @property
    def total(self) -> int:
        return max(0, self.range_end - self.range_start)

    @property
    def blocked_count(self) -> int:
        return sum(len(v) for v in self.blocked.values())

    @property
    def all_pages_accounted_for(self) -> bool:
        return self.total > 0 and not self.blocked

    def summary_lines(self) -> list[str]:
        lines = []
        if self.device_pages:
            d = self.device_pages
            lines.append(
                f"Pendant now: total {d['total']}, free {d['free']}, "
                f"oldest {d['oldest']}, newest {d['newest']}"
            )
        else:
            lines.append("Pendant not asked (offline plan): using the page map's own range.")
        lines.append(f"Device pages looked at: {self.total} (index {self.range_start}..{self.range_end - 1})")
        lines.append(f"Provably safe on this computer: {len(self.safe_indexes)}")
        lines.append(f"  of those, an unbroken run from the oldest page: {self.safe_prefix}")
        if self.blocked:
            lines.append(f"NOT proven safe: {self.blocked_count}")
            for reason, indexes in self.blocked.items():
                lines.append(f"  {len(indexes)} page(s): {reason} (first index {indexes[0]})")
        lines.extend(self.notes)
        return lines


def plan_free_storage(
    report: BackupReport,
    sync_state: SyncState,
    page_map: PageIndexMap,
    device_pages: Optional[dict] = None,
) -> FreePlan:
    plan = FreePlan(device_pages=device_pages)
    mapped = page_map.indexes()

    if device_pages:
        plan.range_start = int(device_pages["oldest"])
        plan.range_end = int(device_pages["newest"])
    elif mapped:
        plan.range_start, plan.range_end = mapped[0], mapped[-1] + 1

    if plan.total == 0:
        plan.notes.append("Nothing on the Pendant to look at (or no page map yet).")
        return plan
    if not mapped:
        plan.notes.append(
            "There is no page map yet. Run Sync once (about 95 minutes for a full Pendant) "
            "so it can record which page is which, then run this again."
        )

    saved_keys = {k.as_str() for k in sync_state.keys()}
    bad_groups = {(g.session, g.run) for g in report.problem_groups}

    def block(reason: str, index: int) -> None:
        plan.blocked.setdefault(reason, []).append(index)

    for index in range(plan.range_start, plan.range_end):
        key = page_map.key_at(index)
        if key is None:
            block("no record of which page this was (needs a fresh Sync)", index)
        elif key.as_str() not in saved_keys:
            block("never saved on this computer", index)
        elif (key.session, key.run) in bad_groups:
            block("belongs to a recording that failed the backup check", index)
        else:
            plan.safe_indexes.append(index)

    run = 0
    safe = set(plan.safe_indexes)
    while plan.range_start + run in safe:
        run += 1
    plan.safe_prefix = run

    if device_pages and mapped and mapped[-1] + 1 != plan.range_end:
        plan.notes.append(
            f"The page map was last recorded up to index {mapped[-1]}, but the Pendant now says "
            f"newest is {plan.range_end}. The Pendant changed since: do a fresh Sync before anything else."
        )
    plan.notes.append("DRY RUN ONLY: nothing was sent to the Pendant and nothing was changed.")
    return plan
