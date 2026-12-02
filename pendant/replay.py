"""Replay a captured notification stream with no Pendant and no Bluetooth.

ReplayTransport quacks like the small slice of bleak's BleakClient that
PendantClient uses, so the REAL notification handler, protocol parsing and
sync logic run unchanged (PendantClient.attach_transport). The timeline starts
when the first command is written (t_ms = 0 in a capture is the first command),
and `speed` scales time: 1 = real time, 20 = twenty times faster, 0 = no delays.

Delivery is gated by command, like the real device: notifications recorded
after the Nth command are only delivered once the client writes its Nth
command (commands.jsonl in the fixture gives the boundaries, exactly by
notification count when present, else by timestamp). Without
commands.jsonl everything is delivered on the first write.

It never sends anything anywhere: write_gatt_char only records the bytes so
tests can check that nothing outside ALLOWED_COMMANDS was ever written.
"""

from __future__ import annotations

import asyncio
import json
from pathlib import Path
from typing import Optional


def load_notifications(path: Path) -> list[tuple[int, bytes]]:
    """Parse notifications.jsonl: one {"t_ms": int, "hex": str} per line.
    File order is kept (a capture is already chronological)."""
    events: list[tuple[int, bytes]] = []
    with open(path, encoding="utf-8") as fh:
        for lineno, line in enumerate(fh, 1):
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
                events.append((int(obj.get("t_ms", 0)), bytes.fromhex(obj["hex"])))
            except (ValueError, KeyError, TypeError) as exc:
                raise ValueError(f"{path.name} line {lineno}: expected {{\"t_ms\", \"hex\"}} ({exc})")
    return events


class ReplayTransport:
    mtu_size = 498
    services: list = []

    def __init__(
        self,
        events: list[tuple[int, bytes]],
        speed: float = 0.0,
        command_times_ms: Optional[list[int]] = None,
        command_offsets: Optional[list[int]] = None,
    ):
        self.events = events
        self.speed = speed
        self.is_connected = True
        self.written: list[bytes] = []
        self._handler = None
        self._tasks: list[asyncio.Task] = []
        self._cmd_times = sorted(command_times_ms) if command_times_ms else [0]
        if command_offsets:
            # Exact: command k was sent after command_offsets[k] notifications.
            offsets = list(command_offsets)
            if not (command_times_ms and len(command_times_ms) == len(offsets)):
                self._cmd_times = [events[o][0] if o < len(events) else 0 for o in offsets]
            bounds = offsets + [len(events)]
            self._groups = [events[bounds[k] : bounds[k + 1]] for k in range(len(offsets))]
            # anything recorded before the first command belongs with the first
            self._groups[0] = events[: bounds[1]]
            return
        # group k = notifications recorded after command k and before command k+1
        self._groups = [[] for _ in self._cmd_times]
        for t_ms, data in events:
            k = max(0, sum(1 for c in self._cmd_times if c <= t_ms) - 1)
            self._groups[k].append((t_ms, data))

    @classmethod
    def from_fixture(cls, fixture_dir: Path, speed: float = 0.0) -> "ReplayTransport":
        fixture_dir = Path(fixture_dir)
        times = offsets = None
        commands = fixture_dir / "commands.jsonl"
        if commands.exists():
            try:
                rows = [json.loads(l) for l in commands.read_text().splitlines() if l.strip()]
                times = [int(r["t_ms"]) for r in rows] or None
                if rows and all("notifications_before" in r for r in rows):
                    offsets = [int(r["notifications_before"]) for r in rows]
            except (ValueError, KeyError, TypeError):
                times = offsets = None  # unreadable: fall back to "all on first write"
        transport = cls(
            load_notifications(fixture_dir / "notifications.jsonl"), speed, times, offsets
        )
        meta = fixture_dir / "meta.json"
        if meta.exists():
            try:
                mtu = json.loads(meta.read_text()).get("mtu")
                if isinstance(mtu, int):
                    transport.mtu_size = mtu
            except (ValueError, OSError):
                pass
        return transport

    # --- the BleakClient surface PendantClient uses -----------------------------
    async def start_notify(self, _char, handler) -> None:
        self._handler = handler

    async def stop_notify(self, _char) -> None:
        pass

    async def write_gatt_char(self, _char, data, response: bool = True) -> None:
        k = len(self.written)
        self.written.append(bytes(data))
        if k < len(self._groups):
            self._tasks.append(asyncio.ensure_future(self._play(k)))

    async def disconnect(self) -> None:
        self.is_connected = False
        for task in self._tasks:
            if not task.done():
                task.cancel()

    # --- playback ---------------------------------------------------------------
    async def _play(self, k: int) -> None:
        loop = asyncio.get_event_loop()
        start = loop.time()
        base_ms = self._cmd_times[k]
        for t_ms, data in self._groups[k]:
            if self.speed > 0:
                wait = start + max(0, t_ms - base_ms) / 1000.0 / self.speed - loop.time()
                if wait > 0:
                    await asyncio.sleep(wait)
            else:
                await asyncio.sleep(0)  # yield so the client's loop gets a turn
            await self._handler(None, data)

    async def wait_until_played(self) -> None:
        """For tests: wait for everything scheduled so far to be delivered."""
        if self._tasks:
            await asyncio.gather(*self._tasks, return_exceptions=True)
