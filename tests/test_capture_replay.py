"""Capture (sync --capture) and replay (sync --replay), tested with a fake
transport: no Bluetooth, no Pendant, only synthetic audio bytes."""

import asyncio
import json
import random

import pytest

from pendant.ble_client import PendantClient
from pendant.capture import CaptureRecorder, assemble_recordings, compare_with_expected, summarize_recordings
from pendant.proto_loader import pb
from pendant.protocol import ALLOWED_COMMANDS, PendantProtocol
from pendant.replay import ReplayTransport, load_notifications
from pendant.sync_state import PageKey, SyncState

from pendant import config

BASE_TS = 1_800_000_000_000
FAKE_ADDRESS = "AA:BB:CC:DD:EE:FF"


@pytest.fixture(autouse=True)
def never_touch_the_real_data_dir():
    """These tests must not write the real data/ folder (sync state, recordings,
    fixtures). Fails the test if anything appears there."""
    before = config.SYNC_STATE_PATH.exists()
    yield
    assert config.SYNC_STATE_PATH.exists() == before, "a test wrote the REAL data/sync_state.json"
    assert not config.REPLAY_OUTPUT_DIR.exists() or before, "a test wrote the real replay_output"


# --- synthetic device traffic ---------------------------------------------------
def _page_msg(session, run, seq, ts, rng):
    page = pb.FlashPage()
    page.absolute_timestamp_ms = ts
    for i in range(6):
        chunk = page.chunks.add()
        chunk.time_offset_ms = i * 100
        chunk.audio_data.codec_beamforming_data = bytes(rng.randrange(256) for _ in range(rng.randrange(50, 90)))
    buf = pb.StorageBufferMsg()
    buf.session, buf.run, buf.seq, buf.index = session, run, seq, seq
    buf.flash_page = page.SerializeToString()
    msg = pb.PendantAllMsg()
    msg.storage_buffer.CopyFrom(buf)
    return msg.SerializeToString()


def _fragments(payload, index, size=200):
    pieces = [payload[i : i + size] for i in range(0, len(payload), size)] or [b""]
    out = []
    for seq, piece in enumerate(pieces):
        env = pb.BLEMessageFromPendantToNative()
        env.index, env.ble_fragment_seq, env.num_fragments, env.payload = index, seq, len(pieces), piece
        out.append(env.SerializeToString())
    return out


def device_stream():
    """(raw notifications in order, {page key: its raw fragments}) for a small
    device: a clock reply, then run (1,1) with 4 pages and run (1,2) with 3.
    The device only sends pages after it receives the download command; see
    FakeDevice.GROUPS."""
    rng = random.Random(7)
    raw, by_key, idx = [], {}, 0
    reply = pb.PendantAllMsg()
    reply.set_current_time_response.success = True
    raw += _fragments(reply.SerializeToString(), idx)
    idx += 1
    for run, count in ((1, 4), (2, 3)):
        for seq in range(count):
            frags = _fragments(_page_msg(1, run, seq, BASE_TS + run * 60_000 + seq * 1000, rng), idx)
            idx += 1
            by_key[PageKey(1, run, seq)] = frags
            raw += frags
    return raw, by_key


class FakeDevice:
    """Plays the device's side for the LIVE path, independent of
    pendant/replay.py: the first notification (the clock reply) is sent when
    the first command arrives, everything else (the pages) when the second
    command (the download request) arrives."""

    mtu_size = 498
    services: list = []
    is_connected = True

    def __init__(self, notifications):
        self._groups = [notifications[:1], notifications[1:]]
        self.written = []
        self._handler = None

    async def start_notify(self, _c, handler):
        self._handler = handler

    async def stop_notify(self, _c):
        pass

    async def write_gatt_char(self, _c, data, response=True):
        k = len(self.written)
        self.written.append(bytes(data))
        if k < len(self._groups):
            asyncio.ensure_future(self._deliver(self._groups[k]))

    async def _deliver(self, group):
        for data in group:
            await asyncio.sleep(0)
            await self._handler(None, data)

    async def disconnect(self):
        self.is_connected = False


def run_sync(device, tmp_path, *, seen_keys=(), capture=True, name="live"):
    """Run the real PendantClient sync against `device`. Returns
    (client, result, capture_dir or None, recordings_dir)."""
    state = SyncState(path=tmp_path / f"{name}_state.json")
    for k in seen_keys:
        state.mark_seen(k)
    rec_dir = tmp_path / f"{name}_recordings"

    async def go():
        client = PendantClient(FAKE_ADDRESS, log=lambda m: None)
        client.download_idle_timeout = 0.2
        client.download_first_page_timeout = 3.0
        await client.attach_transport(device)
        recorder = None
        if capture:
            recorder = CaptureRecorder(is_new_page=state.is_new, log=lambda m: None, root=tmp_path / "fixtures")
            client.capture = recorder
        try:
            await client.sync_time()
            result = await client.sync_recordings(state, recordings_dir=rec_dir)
        finally:
            if recorder:
                recorder.close_quietly()
            await client.disconnect()
        return client, result, (recorder.dir if recorder else None)

    client, result, cap_dir = asyncio.run(go())
    return client, result, cap_dir, rec_dir


def opus_files(rec_dir):
    return {p.name: p.read_bytes() for p in sorted(rec_dir.rglob("*.opus"))}


# --- capture ---------------------------------------------------------------------
def test_capture_writes_all_expected_files(tmp_path):
    raw, _ = device_stream()
    _client, result, cap, _rec = run_sync(FakeDevice(raw), tmp_path, seen_keys=[PageKey(9, 9, 9)])

    for name in ("notifications.jsonl", "commands.jsonl", "meta.json", "expected.json"):
        assert (cap / name).exists(), name
    assert list((cap / "recordings").rglob("*.opus")), "decoded recordings were not copied"

    lines = [json.loads(l) for l in (cap / "notifications.jsonl").read_text().splitlines()]
    assert len(lines) == len(raw)
    assert all(set(l) == {"t_ms", "hex"} for l in lines)
    assert [bytes.fromhex(l["hex"]) for l in lines] == raw  # byte-exact, in order
    assert [l["t_ms"] for l in lines] == sorted(l["t_ms"] for l in lines)

    cmds = [json.loads(l) for l in (cap / "commands.jsonl").read_text().splitlines()]
    assert [c["type"] for c in cmds] == ["set_current_time", "download_flash_pages"]

    meta = json.loads((cap / "meta.json").read_text())
    assert {"tool_version", "firmware", "mtu", "python", "bleak", "pages_captured"} <= set(meta)
    assert meta["mtu"] == 498 and meta["pages_captured"] == 7

    expected = json.loads((cap / "expected.json").read_text())
    assert expected["pages_new"] == 7
    assert [r["page_count"] for r in expected["recordings"]] == [4, 3]
    assert all(len(r["sha256"]) == 64 for r in expected["recordings"])
    assert result.pages_new == 7


def test_capture_contains_no_device_address(tmp_path):
    raw, _ = device_stream()
    _c, _r, cap, _rec = run_sync(FakeDevice(raw), tmp_path)
    for f in cap.rglob("*"):
        if f.is_file() and f.suffix in (".json", ".jsonl"):
            assert FAKE_ADDRESS.lower() not in f.read_text().lower(), f.name
    meta = json.loads((cap / "meta.json").read_text())
    assert not [k for k in meta if "mac" in k.lower() or "address" in k.lower()]


def test_capture_skips_pages_already_downloaded_for_privacy(tmp_path):
    raw, by_key = device_stream()
    already = [PageKey(1, 1, 0), PageKey(1, 1, 1)]  # downloaded in an earlier sync
    _c, result, cap, _rec = run_sync(FakeDevice(raw), tmp_path, seen_keys=already)

    written = (cap / "notifications.jsonl").read_text()
    for key in already:
        for frag in by_key[key]:
            assert frag.hex() not in written, f"{key} was written to the capture"
    for key, frags in by_key.items():
        if key not in already:
            assert all(f.hex() in written for f in frags)

    meta = json.loads((cap / "meta.json").read_text())
    assert meta["pages_skipped_already_downloaded"] == 2
    assert meta["pages_captured"] == 5
    expected = json.loads((cap / "expected.json").read_text())
    assert expected["pages_received"] == 5
    assert expected["recordings"][0]["page_count"] == 2  # run (1,1) now has only its 2 new pages
    assert result.pages_already_seen == 2  # the normal sync accounting is unchanged


# --- replay ----------------------------------------------------------------------
def test_replay_produces_identical_recordings_to_the_live_path(tmp_path):
    raw, _ = device_stream()
    _c, live_result, cap, live_rec = run_sync(FakeDevice(raw), tmp_path)

    replay_transport = ReplayTransport.from_fixture(cap, speed=0)
    state = SyncState(path=tmp_path / "replay_state.json")
    replay_rec = tmp_path / "replay_recordings"

    async def go():
        client = PendantClient("replay", log=lambda m: None)
        client.download_idle_timeout = 0.2
        await client.attach_transport(replay_transport)
        await client.sync_time()
        result = await client.sync_recordings(state, recordings_dir=replay_rec)
        await client.disconnect()
        return client, result

    client, replay_result = asyncio.run(go())

    live_files, replay_files = opus_files(live_rec), opus_files(replay_rec)
    assert live_files and live_files == replay_files  # same names, byte-identical audio
    assert replay_result.pages_new == live_result.pages_new
    assert replay_result.pages_received == live_result.pages_received

    recordings, counts = assemble_recordings(client._download_pages)
    expected = json.loads((cap / "expected.json").read_text())
    assert compare_with_expected(summarize_recordings(recordings, counts), expected) == []


def test_replay_honours_timing_scaled_by_speed(tmp_path):
    events = [(0, b"a"), (400, b"b")]
    got = []

    async def handler(_s, data):
        got.append((asyncio.get_event_loop().time(), data))

    async def go(speed):
        t = ReplayTransport(events, speed=speed)
        await t.start_notify(None, handler)
        got.clear()
        await t.write_gatt_char(None, b"x")
        await t.wait_until_played()
        return got[1][0] - got[0][0]

    assert asyncio.run(go(1)) == pytest.approx(0.4, abs=0.15)
    assert asyncio.run(go(8)) < 0.15
    assert asyncio.run(go(0)) < 0.15


def test_replay_only_delivers_pages_after_the_download_command():
    events = [(5, b"clock-reply"), (100, b"page-1"), (140, b"page-2")]
    got = []

    async def handler(_s, data):
        got.append(data)

    async def go():
        t = ReplayTransport(events, speed=0, command_times_ms=[0, 90])
        await t.start_notify(None, handler)
        await t.write_gatt_char(None, b"set_current_time")
        await t.wait_until_played()
        after_first = list(got)
        await t.write_gatt_char(None, b"download")
        await t.wait_until_played()
        return after_first, list(got)

    after_first, after_second = asyncio.run(go())
    assert after_first == [b"clock-reply"]
    assert after_second == [b"clock-reply", b"page-1", b"page-2"]


def test_replay_boundaries_are_exact_even_when_timestamps_tie():
    # The clock reply and the page share a millisecond with the download
    # command: only the notification count can order them correctly.
    events = [(7, b"clock-reply"), (7, b"page-1"), (7, b"page-2")]
    got = []

    async def handler(_s, data):
        got.append(data)

    async def go():
        t = ReplayTransport(events, speed=0, command_times_ms=[0, 7], command_offsets=[0, 1])
        await t.start_notify(None, handler)
        await t.write_gatt_char(None, b"set_current_time")
        await t.wait_until_played()
        first = list(got)
        await t.write_gatt_char(None, b"download")
        await t.wait_until_played()
        return first, list(got)

    first, both = asyncio.run(go())
    assert first == [b"clock-reply"]
    assert both == [b"clock-reply", b"page-1", b"page-2"]


def test_empty_sync_state_is_used_not_swapped_for_the_real_one(tmp_path):
    """Regression: `sync_state or SyncState()` treated an EMPTY state as falsy
    and silently used the real data/sync_state.json instead."""
    raw, _ = device_stream()
    state_path = tmp_path / "live_state.json"
    _c, result, _cap, _rec = run_sync(FakeDevice(raw), tmp_path, capture=False)
    assert result.pages_new == 7
    assert json.loads(state_path.read_text())["seen_pages"]  # saved to OUR path


def test_load_notifications_rejects_garbage(tmp_path):
    bad = tmp_path / "notifications.jsonl"
    bad.write_text('{"t_ms": 1, "hex": "zz"}\n')
    with pytest.raises(ValueError):
        load_notifications(bad)


def test_compare_detects_a_difference():
    a = {"pages_received": 1, "recordings": [{"session": 1, "sha256": "aa"}]}
    assert compare_with_expected(a, a) == []
    b = {"pages_received": 1, "recordings": [{"session": 1, "sha256": "bb"}]}
    assert compare_with_expected(a, b) != []


# --- safety ----------------------------------------------------------------------
def test_only_allowlisted_commands_are_ever_sent(tmp_path):
    raw, _ = device_stream()
    device = FakeDevice(raw)
    _c, _r, cap, _rec = run_sync(device, tmp_path)

    allowed_fields = set(ALLOWED_COMMANDS)
    assert device.written
    for data in device.written:
        envelope = pb.BLEMessageFromNativeToPendant()
        envelope.ParseFromString(data)
        cmd = pb.ServerCommandMsg()
        cmd.ParseFromString(envelope.payload)
        assert cmd.WhichOneof("content") in allowed_fields
        if cmd.WhichOneof("content") == "download_flash_pages":
            assert cmd.download_flash_pages.batch_mode_enabled
            assert not cmd.download_flash_pages.real_time_mode_enabled

    for line in (cap / "commands.jsonl").read_text().splitlines():
        assert json.loads(line)["type"] in ALLOWED_COMMANDS


@pytest.mark.parametrize("bad", ["factory_reset_pendant", "clear_pendant_storage", "set_ble_pair", "unpair_bluetooth"])
def test_disallowed_command_is_refused_and_not_recorded(tmp_path, bad):
    device = FakeDevice([])
    recorder = CaptureRecorder(is_new_page=lambda k: True, log=lambda m: None, root=tmp_path)

    async def go():
        client = PendantClient("x", log=lambda m: None)
        await client.attach_transport(device)
        client.capture = recorder
        with pytest.raises(ValueError):
            await client._send(bad)

    asyncio.run(go())
    recorder.close_quietly()
    assert device.written == []
    assert (recorder.dir / "commands.jsonl").read_text() == ""


def test_allowlist_is_unchanged():
    assert ALLOWED_COMMANDS == {"get_device_info", "get_device_status", "set_current_time", "download_flash_pages"}
    assert PendantProtocol().create_command("get_device_status")
