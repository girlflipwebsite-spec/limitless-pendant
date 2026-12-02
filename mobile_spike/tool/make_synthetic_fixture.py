"""Generate the SYNTHETIC replay fixture in assets/fixtures/synthetic/.

Why: the developer has no Pendant, and prompt 02a (a real capture) has not
been run yet. This builds a fixture with the same shape a real capture has
(raw BLE notifications, fragmented across the MTU, with timestamps) but with
FAKE audio bytes: no real recording, no MAC address, nothing private.

expected.json is computed by the Mac tool's own Python code
(pendant/protocol.py + pendant/audio_store.py), so the Dart implementation is
checked against the reference implementation, not against itself.

Run from the repo root (needs `pip install protobuf`):
    python mobile_spike/tool/make_synthetic_fixture.py
"""

import hashlib
import json
import random
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO))

from pendant.audio_store import DownloadedPage, RecordingAssembler  # noqa: E402
from pendant.proto_loader import pb  # noqa: E402
from pendant.protocol import PendantProtocol  # noqa: E402

OUT = REPO / "mobile_spike" / "assets" / "fixtures" / "synthetic"
FRAGMENT_PAYLOAD_BYTES = 470  # keeps each BLE envelope under MTU 498 - 3
BASE_TS_MS = 1_800_000_000_000  # 2027-01-15, comfortably after the 2020 floor

rng = random.Random(20261202)  # deterministic: the fixture never changes by accident


def fake_page(session: int, run: int, seq: int, abs_ts_ms: int, err: int = 0):
    """A StorageBufferMsg whose FlashPage carries fake 'opus' bytes."""
    page = pb.FlashPage()
    page.absolute_timestamp_ms = abs_ts_ms
    page.boot_uptime_ms = 1000 + seq * 1000
    for i in range(10):
        chunk = page.chunks.add()
        chunk.time_offset_ms = i * 100
        chunk.audio_data.codec_beamforming_data = bytes(
            rng.randrange(256) for _ in range(rng.randrange(60, 110))
        )
        chunk.audio_data.num_frames = 1
    buf = pb.StorageBufferMsg()
    buf.ingest_type = pb.INGEST_TYPE_AUDIO
    buf.session = session
    buf.run = run
    buf.seq = seq
    buf.index = seq
    buf.flash_page = page.SerializeToString()
    if err:
        buf.flash_page_error = err
    msg = pb.PendantAllMsg()
    msg.storage_buffer.CopyFrom(buf)
    return msg.SerializeToString()


def fragment(payload: bytes, index: int):
    """Split a payload into BLEMessageFromPendantToNative envelopes."""
    pieces = [
        payload[i : i + FRAGMENT_PAYLOAD_BYTES]
        for i in range(0, len(payload), FRAGMENT_PAYLOAD_BYTES)
    ] or [b""]
    out = []
    for seq, piece in enumerate(pieces):
        env = pb.BLEMessageFromPendantToNative()
        env.index = index
        env.ble_fragment_seq = seq
        env.num_fragments = len(pieces)
        env.payload = piece
        out.append(env.SerializeToString())
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    events = []  # (t_ms, bytes)
    msg_index = 0

    def emit(t_ms: int, payload: bytes):
        nonlocal msg_index
        for env in fragment(payload, msg_index):
            events.append((t_ms, env))
        msg_index += 1

    # --- replies to the three setup commands ---------------------------------
    m = pb.PendantAllMsg()
    m.set_current_time_response.success = True
    emit(20, m.SerializeToString())

    m = pb.PendantAllMsg()
    m.device_status.storage_state.total_capture_pages = 1000
    m.device_status.storage_state.free_capture_pages = 960
    m.device_status.recording_status.recording_state = 0
    emit(70, m.SerializeToString())

    m = pb.PendantAllMsg()
    m.battery_status.soc = 87
    m.battery_status.state = 2
    emit(90, m.SerializeToString())

    m = pb.PendantAllMsg()
    m.device_info.firmware_version = "0.0.0 synthetic"
    emit(120, m.SerializeToString())

    # --- the download: three recordings + a duplicate + a bad page ----------
    # (session, run, page count, first-page timestamp)
    plan = [
        (1, 1, 12, BASE_TS_MS),              # normal recording
        (1, 2, 5, BASE_TS_MS + 600_000),     # normal, ten minutes later
        (2, 1, 8, 0),                        # device clock was never set -> no timestamp
    ]
    t = 200
    pages_in_order = []  # list of (key, abs_ts) in arrival order, bad pages excluded
    for session, run, count, ts0 in plan:
        for seq in range(count):
            ts = (ts0 + seq * 1000) if ts0 else 0
            emit(t, fake_page(session, run, seq, ts))
            pages_in_order.append((session, run, seq))
            t += 40 + (700 if seq % 6 == 5 else 0)  # bursts with pauses, like the real device
            if (session, run, seq) == (1, 1, 5):
                # The device re-sends a page: same key, must count as already seen.
                emit(t, fake_page(session, run, seq, ts))
                pages_in_order.append((session, run, seq))
                t += 40
        if (session, run) == (1, 1):
            # A page the device reports as unreadable: must be skipped.
            emit(t, fake_page(1, 1, 99, BASE_TS_MS, err=pb.FLASH_PAGE_ERROR_CORRUPT))
            t += 40

    events.sort(key=lambda e: e[0])
    with open(OUT / "notifications.jsonl", "w") as f:
        for t_ms, raw in events:
            f.write(json.dumps({"t_ms": t_ms, "hex": raw.hex()}) + "\n")

    # --- commands.jsonl: what our app sends -------------------------------------
    with open(OUT / "commands.jsonl", "w") as f:
        for t_ms, name in [(0, "set_current_time"), (10, "get_device_status"),
                           (20, "get_device_info"), (30, "download_flash_pages")]:
            f.write(json.dumps({"t_ms": t_ms, "type": name}) + "\n")

    # --- expected.json, computed by the REFERENCE (Python) implementation -------
    proto = PendantProtocol()
    seen = set()
    assembler = RecordingAssembler()
    received = new = already = 0
    for _t, raw in events:
        payload = proto.parse_ble_message(raw)
        if payload is None:
            continue
        resp = proto.parse_response(payload)
        if resp["type"] != "storage_buffer" or resp.get("error"):
            continue
        received += 1
        key = (resp["session"], resp["run"], resp["seq"])
        if key in seen:
            already += 1
            continue
        seen.add(key)
        new += 1
        audio = proto.extract_audio_from_flash_page(resp["flash_page"])
        assembler.add_page(
            DownloadedPage(resp["session"], resp["run"], resp["seq"], resp["index"], audio)
        )

    recordings = []
    for rec in assembler.finish():
        recordings.append(
            {
                "session": rec.session,
                "run": rec.run,
                "first_absolute_timestamp_ms": rec.first_absolute_timestamp_ms,
                "page_count": rec.page_count,
                "opus_bytes": len(rec.opus_data),
                "encrypted_bytes": rec.encrypted_bytes,
                "sha256": hashlib.sha256(bytes(rec.opus_data)).hexdigest(),
            }
        )
    expected = {
        "pages_received": received,
        "pages_new": new,
        "pages_already_seen": already,
        "recordings": recordings,
    }
    (OUT / "expected.json").write_text(json.dumps(expected, indent=2) + "\n")

    (OUT / "meta.json").write_text(
        json.dumps(
            {
                "synthetic": True,
                "note": "Fake audio bytes generated by tool/make_synthetic_fixture.py. "
                "Not a real recording. Replace/add real captures from prompt 02a.",
                "notifications": len(events),
                "mtu_assumed": 498,
            },
            indent=2,
        )
        + "\n"
    )
    print(f"wrote {OUT}: {len(events)} notifications, {received} pages "
          f"({new} new, {already} already seen), {len(recordings)} recordings")


if __name__ == "__main__":
    main()
