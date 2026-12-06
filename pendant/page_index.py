"""Remembers WHICH device page index held WHICH recording page.

The Pendant numbers every flash page (StorageBufferMsg.index). Sync state only
remembers each page's (session, run, seq) key, not where on the device it
lives. Before anyone can even consider freeing space on the Pendant, we must
know, for every device page index, exactly which saved page it was. This file
records that, as a side effect of every download. It is pure bookkeeping:
nothing here talks to a device or deletes anything.
"""

import json
from datetime import datetime
from pathlib import Path
from typing import Optional

from .sync_state import PageKey


class PageIndexMap:
    """device page index -> (session, run, seq), plus when/where it was seen."""

    def __init__(self, path: Path):
        self.path = Path(path)
        self._pages: dict[int, str] = {}
        self._conflicts: set[int] = set()
        self.device_address: Optional[str] = None
        self.recorded_at_iso: Optional[str] = None
        self._load()

    def _load(self) -> None:
        if not self.path.exists():
            return
        try:
            data = json.loads(self.path.read_text())
            self._pages = {int(k): v for k, v in data.get("pages", {}).items()}
            self._conflicts = {int(i) for i in data.get("conflicts", [])}
        except (json.JSONDecodeError, OSError, ValueError, AttributeError, TypeError):
            self._pages, self._conflicts = {}, set()
            return
        self.device_address = data.get("device_address")
        self.recorded_at_iso = data.get("recorded_at_iso")

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        tmp = self.path.with_suffix(".tmp")
        tmp.write_text(
            json.dumps(
                {
                    "device_address": self.device_address,
                    "recorded_at_iso": self.recorded_at_iso,
                    "conflicts": sorted(self._conflicts),
                    "pages": {str(i): key for i, key in sorted(self._pages.items())},
                },
                separators=(",", ":"),
            )
        )
        tmp.replace(self.path)

    def begin_download(self) -> None:
        """Start a fresh download: forget the old map. Each full download
        re-records every page, and an interrupted one must leave a SMALLER
        map (fewer pages provably known), never a stale one."""
        self._pages.clear()
        self._conflicts.clear()

    def record(self, index: int, key: PageKey, device_address: Optional[str] = None) -> None:
        index = int(index)
        old = self._pages.get(index)
        if old is not None and old != key.as_str():
            # Two different pages claim the same device index within one
            # download: never trust this index (it is never reported by key_at).
            self._conflicts.add(index)
        self._pages[index] = key.as_str()
        if device_address:
            self.device_address = device_address
        self.recorded_at_iso = datetime.now().isoformat()

    def conflicts(self) -> list[int]:
        return sorted(self._conflicts)

    def key_at(self, index: int) -> Optional[PageKey]:
        if index in self._conflicts:
            return None
        raw = self._pages.get(index)
        if raw is None:
            return None
        try:
            session, run, seq = (int(part) for part in raw.split(":"))
        except ValueError:
            return None
        return PageKey(session, run, seq)

    def indexes(self) -> list[int]:
        return sorted(self._pages)

    def __len__(self) -> int:
        return len(self._pages)
