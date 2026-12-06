"""BLE client for talking to the Pendant, via bleak (cross-platform, uses
CoreBluetooth on macOS).

Pairing note (resolved - see CLAUDE.md Section 7.2): the Pendant is a
BLE-only custom peripheral, not a classic Bluetooth device, and it does not
show up in System Settings > Bluetooth to manually pair. Confirmed on real
hardware that no pairing/bonding step is needed at all: `scan()` +
`connect()` alone are sufficient. The actual blocker turned out to be
unrelated to pairing entirely - see the note on `_send()` below.

Everything here is read-only with respect to the device: it only ever sends
the commands in protocol.ALLOWED_COMMANDS (info/status/clock-sync/download).
"""

import asyncio
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Callable, Optional

from .audio_store import DownloadedPage, RecordingAssembler, save_recording
from .config import (
    AUDIO_DATA_CHAR_UUID,
    AUDIO_SERVICE_UUID,
    CONTROL_CHAR_UUID,
    KNOWN_STANDARD_UUIDS,
    get_pendant_address,
    save_pendant_address,
)
from .page_index import PageIndexMap
from .protocol import PendantProtocol
from .sync_state import SyncState

READ_TIMEOUT_SEC = 10.0

# How long to wait after the last StorageBufferMsg page before deciding the
# download is finished. The protocol has no explicit "download complete"
# message (see PROTOCOL.md) so this is a heuristic - if real hardware shows a
# clearer end-of-download signal (e.g. a status message with 0% pending),
# switch to that instead once Phase 2 confirms it.
#
# Real-device finding (2026-12-01): 5s was too short. The Pendant streams
# pages in bursts with pauses, and the download was being cut off while pages
# were still arriving (more storage_buffer notifications showed up in the log
# after the summary was printed), so the newest recordings were never
# received and every sync reported "0 new". Use a generous idle window, and
# only cap total time as a safety net.
DOWNLOAD_IDLE_TIMEOUT_SEC = 30.0
DOWNLOAD_FIRST_PAGE_TIMEOUT_SEC = 60.0
DOWNLOAD_MAX_TOTAL_SEC = 4 * 3600.0  # a full 95k-page device takes ~95 min at ~17 pages/s
CONNECT_SCAN_TIMEOUT_SEC = 10.0
COMMAND_RESPONSE_TIMEOUT_SEC = 15.0


@dataclass
class ScanResult:
    address: str
    name: Optional[str]
    rssi: Optional[int]
    is_pendant: bool
    match_reason: str


@dataclass
class SyncResult:
    pages_received: int = 0
    pages_new: int = 0
    pages_already_seen: int = 0
    recordings_saved: list[dict] = field(default_factory=list)
    any_encrypted: bool = False
    # Diagnostics: why the download ended and what range the device sent.
    stop_reason: str = "unknown"
    index_min: Optional[int] = None
    index_max: Optional[int] = None
    session_min: Optional[int] = None
    session_max: Optional[int] = None


class PendantClient:
    def __init__(self, address: str, log: Optional[Callable[[str], None]] = None):
        self.address = address
        self.protocol = PendantProtocol()
        self._client = None  # bleak.BleakClient, set on connect()
        self._log = log or (lambda msg: None)

        self._pending_single_response: Optional[asyncio.Future] = None
        self._awaited_response_type: Optional[str] = None
        self._battery_level: Optional[dict] = None
        self._download_pages: list[DownloadedPage] = []
        self._downloading = False
        self._download_active = False
        self._last_page_at: Optional[float] = None

        # Optional read-only listener (pendant/capture.py). It only observes
        # notifications and the names of commands we send; it sends nothing.
        self.capture = None
        # Instance copies of the download timeouts so replay/tests can shorten
        # them. Real use keeps the module defaults above.
        self.download_idle_timeout = DOWNLOAD_IDLE_TIMEOUT_SEC
        self.download_first_page_timeout = DOWNLOAD_FIRST_PAGE_TIMEOUT_SEC
        self.download_max_total = DOWNLOAD_MAX_TOTAL_SEC

    async def _notification_handler(self, _sender, data: bytes) -> None:
        if self.capture is not None:
            self.capture.record_notification(data)
        try:
            payload = self.protocol.parse_ble_message(data)
        except Exception as exc:
            self._log(f"  [warn] failed to parse BLE envelope: {exc}")
            return
        if payload is None:
            if not self._downloading:
                self._log(f"  [debug] received BLE fragment ({len(data)} bytes), waiting for the rest")
            return  # waiting on more fragments

        try:
            response = self.protocol.parse_response(payload)
        except Exception as exc:
            self._log(f"  [warn] failed to parse response payload: {exc}")
            return

        rtype = response.get("type")
        # Bulk audio pages arrive by the thousand during a sync; logging each
        # one floods the log (and the GUI's browser page) for no benefit.
        if rtype != "storage_buffer":
            self._log(f"  [debug] received response type={rtype!r} ({len(payload)} bytes)")
        if rtype not in ("storage_buffer",):
            # Raw hex for anything except bulk audio pages (flash_page data
            # can be large) - lets us hand-verify field parsing against the
            # real device's actual bytes when a parsed value looks wrong.
            self._log(f"    [debug] raw payload: {payload.hex()}")

        if rtype == "battery_status":
            self._battery_level = response

        if rtype == "storage_buffer":
            self._last_page_at = asyncio.get_event_loop().time()
            error = response.get("error", 0)
            if error:
                self._log(f"  [warn] flash page reported error code {error}, skipping")
            else:
                audio = self.protocol.extract_audio_from_flash_page(response["flash_page"])
                self._download_pages.append(
                    DownloadedPage(
                        session=response["session"],
                        run=response["run"],
                        seq=response["seq"],
                        index=response["index"],
                        audio=audio,
                    )
                )

        if (
            self._pending_single_response is not None
            and not self._pending_single_response.done()
            and rtype == self._awaited_response_type
        ):
            self._pending_single_response.set_result(response)

    async def connect(self) -> bool:
        from bleak import BleakClient, BleakScanner

        self._log(f"Scanning for {self.address} ({CONNECT_SCAN_TIMEOUT_SEC}s)...")
        devices = await BleakScanner.discover(timeout=CONNECT_SCAN_TIMEOUT_SEC, return_adv=True)

        device = None
        for addr, (dev, _adv) in devices.items():
            if addr.upper() == self.address.upper():
                device = dev
                break

        if device is None:
            self._log(
                "Device not found during scan. Make sure it's powered on, awake (tap it), "
                "and not connected to a phone via the official Limitless app - only one "
                "central device can hold its BLE connection at a time."
            )
            return False

        self._client = BleakClient(device, timeout=20.0)
        await self._client.connect()

        if not self._client.is_connected:
            self._log("Connect attempt did not report success.")
            return False

        mtu = getattr(self._client, "mtu_size", None)
        self._log(f"Connected. MTU={mtu}")

        await self._client.start_notify(AUDIO_DATA_CHAR_UUID, self._notification_handler)
        return True

    async def reconnect(self) -> bool:
        """Drop the current (possibly dead) Bluetooth link and connect again."""
        try:
            if self._client is not None:
                await self._client.disconnect()
        except Exception:
            pass
        self._client = None
        return await self.connect()

    async def attach_transport(self, transport) -> None:
        """Use a stand-in for bleak's BleakClient (pendant/replay.py) instead
        of scanning and connecting. Everything else, including the
        notification handler and the command allowlist, is unchanged."""
        self._client = transport
        await transport.start_notify(AUDIO_DATA_CHAR_UUID, self._notification_handler)

    async def explore_services(self) -> None:
        """List every GATT service/characteristic this device exposes, and
        try reading any standard (non-custom) readable characteristics.

        Purely read-only and diagnostic - sends no protocol commands at all.
        Useful for two things: (1) seeing exactly what's really on the
        device instead of guessing from PROTOCOL.md, and (2) a standard
        characteristic read can sometimes trigger BLE bonding automatically
        if that characteristic requires encryption, which might be the
        missing piece for the custom protocol commands to get a response.
        """
        for service in self._client.services:
            name = KNOWN_STANDARD_UUIDS.get(service.uuid.lower(), "")
            self._log(f"Service {service.uuid} {name}")
            for char in service.characteristics:
                char_name = KNOWN_STANDARD_UUIDS.get(char.uuid.lower(), "")
                props = ",".join(char.properties)
                self._log(f"  Characteristic {char.uuid} [{props}] {char_name}")

                # Only try reading standard (Bluetooth SIG) characteristics
                # here - custom Pendant characteristics are handled through
                # the actual protocol commands, not raw reads.
                if "read" in char.properties and char.uuid.lower() in KNOWN_STANDARD_UUIDS:
                    try:
                        value = await asyncio.wait_for(
                            self._client.read_gatt_char(char.uuid), timeout=READ_TIMEOUT_SEC
                        )
                        self._log(f"    -> read succeeded: {bytes(value).hex()}")
                    except Exception as exc:
                        self._log(f"    -> read failed: {exc}")

    async def disconnect(self) -> None:
        if self._client and self._client.is_connected:
            try:
                await self._client.stop_notify(AUDIO_DATA_CHAR_UUID)
            except Exception:
                pass
            await self._client.disconnect()

    async def _send(self, cmd_type: str, **kwargs) -> None:
        cmd = self.protocol.create_command(cmd_type, **kwargs)
        if self.capture is not None:
            self.capture.record_command(cmd_type)
        self._log(f"  [debug] sending command {cmd_type!r} ({len(cmd)} bytes, write-with-response)")
        # Confirmed on real hardware: write-without-response silently never
        # reached the device's application layer (no GATT error, but also
        # no notification ever came back, for any command). Switching to a
        # real Write Request (response=True), which the Control
        # characteristic also advertises support for, fixed it completely.
        await self._client.write_gatt_char(CONTROL_CHAR_UUID, cmd, response=True)

    async def delete_page(self, page_index: int, confirm: str) -> None:
        """Delete ONE flash page from the device (destructive). Only
        pendant/erase_pages.py should call this, after its own safety checks.
        The device's reply (if any) is only logged: the caller confirms the
        effect by reading the status afterwards."""
        cmd = self.protocol.create_delete_page_command(page_index, confirm=confirm)
        self._log(f"  [ERASE] deleting device page {page_index} ({len(cmd)} bytes, write-with-response)")
        await self._client.write_gatt_char(CONTROL_CHAR_UUID, cmd, response=True)

    async def _request(self, cmd_type: str, awaited_response_type: str, **kwargs) -> dict:
        """Send a command and wait for the matching response type."""
        loop = asyncio.get_event_loop()
        self._pending_single_response = loop.create_future()
        self._awaited_response_type = awaited_response_type
        await self._send(cmd_type, **kwargs)
        try:
            return await asyncio.wait_for(
                self._pending_single_response, timeout=COMMAND_RESPONSE_TIMEOUT_SEC
            )
        finally:
            self._pending_single_response = None
            self._awaited_response_type = None

    async def get_info(self) -> dict:
        return await self._request("get_device_info", "device_info")

    async def get_status(self) -> dict:
        status = await self._request("get_device_status", "device_status")
        if self._battery_level:
            status["battery"] = self._battery_level
        return status

    async def sync_time(self) -> dict:
        return await self._request("set_current_time", "set_current_time_response")

    async def sync_recordings(
        self,
        sync_state: Optional[SyncState] = None,
        recordings_dir: Optional[Path] = None,
        max_minutes: Optional[float] = None,
        save_every_pages: int = 2000,
        page_index: Optional[PageIndexMap] = None,
    ) -> SyncResult:
        """Download all flash pages currently on the device, save any new
        recordings to disk organized by date, and update sync_state so
        already-downloaded pages aren't re-saved next time. `recordings_dir`
        overrides where recordings are written (used by sync --replay so
        replays never touch the real data/recordings folder). `max_minutes`
        overrides the overall download time limit. Finished recordings and the
        sync state are saved every `save_every_pages` pages DURING the
        download, so a long download that is interrupted (disconnect, crash,
        Ctrl+C) keeps everything received so far."""
        # `is None`, not `or`: SyncState defines __len__, so an EMPTY state is
        # falsy and `or` would silently swap it for the real data/sync_state.json.
        if sync_state is None:
            sync_state = SyncState()
        # Which device page index held which page: pure bookkeeping, kept next
        # to the sync state (see pendant/page_index.py).
        if page_index is None:
            page_index = PageIndexMap(sync_state.path.with_name("page_index.json"))
        page_index.begin_download()
        self._download_pages = []
        self._last_page_at = None

        self._log("Downloading recordings (this can take a while for a full device)...")
        self._downloading = True
        await self._send("download_flash_pages", batch=True, realtime=False)

        if max_minutes is not None:
            self.download_max_total = max_minutes * 60

        result = SyncResult()
        downloaded_at = datetime.now()
        processed = 0

        def flush(final: bool) -> None:
            """Save the pages received so far. Unless `final`, the newest
            (session, run) group is held back: it may still be arriving, and
            a recording must not be split across two files mid-download."""
            nonlocal processed
            pages = self._download_pages
            end = len(pages)
            if not final and end:
                last_group = (pages[-1].session, pages[-1].run)
                while end > processed and (pages[end - 1].session, pages[end - 1].run) == last_group:
                    end -= 1
            if end <= processed:
                return
            assembler = RecordingAssembler()
            for page in pages[processed:end]:
                page_index.record(page.index, page.key, self.address)
                if sync_state.is_new(page.key):
                    result.pages_new += 1
                    assembler.add_page(page)
                    sync_state.mark_seen(page.key)
                else:
                    result.pages_already_seen += 1
            save_kwargs = {} if recordings_dir is None else {"base_dir": recordings_dir}
            for recording in assembler.finish():
                saved = save_recording(recording, downloaded_at=downloaded_at, **save_kwargs)
                result.recordings_saved.append(saved)
                if saved["is_encrypted"]:
                    result.any_encrypted = True
            sync_state.last_sync_iso = downloaded_at.isoformat()
            sync_state.save()
            page_index.save()
            processed = end

        # Wait for the first page, then keep waiting until pages stop
        # arriving for DOWNLOAD_IDLE_TIMEOUT_SEC (see module docstring).
        loop = asyncio.get_event_loop()
        start = loop.time()
        next_progress = 500
        last_flush_count = 0
        stop_reason = "interrupted before the download finished"
        try:
            while True:
                await asyncio.sleep(0.5)
                now = loop.time()
                count = len(self._download_pages)
                if count >= next_progress:
                    self._log(f"  ...{count} pages received so far ({int(now - start)}s)")
                    next_progress += 500
                if count - last_flush_count >= save_every_pages:
                    flush(final=False)
                    last_flush_count = count
                    self._log(f"  ...saved so far: {processed} pages processed, {len(sync_state)} remembered")
                if count and self._last_page_at is not None:
                    if now - self._last_page_at > self.download_idle_timeout:
                        stop_reason = (
                            f"no new page for {self.download_idle_timeout:.0f}s (device finished or paused)"
                        )
                        break
                elif now - start > self.download_first_page_timeout:
                    self._log("  [warn] no pages received from the device")
                    stop_reason = "no page ever arrived"
                    break
                if now - start > self.download_max_total:
                    self._log(
                        "  [warn] download hit the overall time limit; the device restarts from its "
                        "oldest page every time, so use a longer --max-minutes to get the rest"
                    )
                    stop_reason = f"hit the overall {self.download_max_total:.0f}s time limit"
                    break
        finally:
            self._downloading = False
            # Even if interrupted, keep every page received so far.
            flush(final=True)

        self._log(f"Download finished: {len(self._download_pages)} pages in {int(loop.time() - start)}s")

        result.pages_received = len(self._download_pages)
        result.stop_reason = stop_reason
        if self._download_pages:
            indices = [p.index for p in self._download_pages]
            sessions = [p.session for p in self._download_pages]
            result.index_min, result.index_max = min(indices), max(indices)
            result.session_min, result.session_max = min(sessions), max(sessions)

        if self.capture is not None:
            try:
                self.capture.finish(self._download_pages, getattr(self._client, "mtu_size", None))
                self._log(
                    f"Capture saved to {self.capture.dir} "
                    f"({self.capture.notifications_written} notifications, "
                    f"{len(self.capture.kept_keys)} pages kept, "
                    f"{self.capture.pages_skipped} already-downloaded pages skipped)"
                )
            except Exception as exc:  # never lose a finished sync over the capture
                self._log(f"  [warn] could not finish the capture: {exc}")
        return result


async def scan_for_pendants(duration: float = 10.0) -> list[ScanResult]:
    from bleak import BleakScanner

    devices = await BleakScanner.discover(timeout=duration, return_adv=True)
    results = []
    for addr, (device, adv) in devices.items():
        name = device.name or (adv.local_name if adv else None)
        is_pendant = False
        reason = ""
        if name and "pendant" in name.lower():
            is_pendant, reason = True, "name match"
        elif adv and AUDIO_SERVICE_UUID.lower() in [str(u).lower() for u in (adv.service_uuids or [])]:
            is_pendant, reason = True, "advertises Pendant audio service UUID"
        results.append(
            ScanResult(
                address=addr,
                name=name,
                rssi=(adv.rssi if adv else None),
                is_pendant=is_pendant,
                match_reason=reason,
            )
        )
    return results


async def resolve_pendant_address(log: Callable[[str], None] = print) -> str:
    """Return the saved Pendant address; if none is saved yet, scan for the
    Pendant, save the address, and return it. Raises RuntimeError with a
    plain-language message if no Pendant is found."""
    try:
        return get_pendant_address()
    except RuntimeError:
        pass
    log("No saved Pendant yet - scanning for it (about 10 seconds)...")
    results = await scan_for_pendants()
    pendants = [r for r in results if r.is_pendant]
    if not pendants:
        raise RuntimeError(
            "No Pendant found nearby. Make sure it is powered on and awake (tap it), "
            "and that it isn't connected to a phone via the official Limitless app, "
            "then try again."
        )
    save_pendant_address(pendants[0].address)
    log(f"Found Pendant {pendants[0].address} - saved for next time.")
    return pendants[0].address
