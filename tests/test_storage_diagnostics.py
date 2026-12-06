"""Diagnostics added to find out why the Pendant's storage is full while our
backup holds far fewer pages: raw storage numbers in `status`, and the page
range + stop reason in the sync result. All read-only, no hardware needed."""


from pendant.protocol import PendantProtocol

# The device_status payload a real, full Pendant sent (storage numbers only).
REAL_FULL_DEVICE_STATUS = bytes.fromhex(
    "2a3512001a0308882720642a0b1080e80518be452880e80530013a02080140014a15"
    "10ba2018f2ffffffffffffffff01201b286030df0132020802"
)


def test_status_exposes_raw_storage_pages_from_a_real_full_device():
    result = PendantProtocol().parse_response(REAL_FULL_DEVICE_STATUS)

    assert result["type"] == "device_status"
    assert result["storage_used_percent"] == 100
    assert result["storage_pages"] == {
        "total": 95232,
        "free": 0,  # proto3 omits zero on the wire; this is the real value
        "oldest": 0,
        "newest": 95232,
        "session": 8894,
    }


def test_sync_result_reports_page_range_and_why_the_download_stopped(tmp_path):
    # Reuse the capture/replay tests' fake device (a clock reply, then runs
    # (1,1) and (1,2)): the real PendantClient sync against a scripted device.
    from test_capture_replay import FakeDevice, device_stream, run_sync

    raw, _ = device_stream()
    _client, result, _cap, _rec = run_sync(FakeDevice(raw), tmp_path, capture=False)

    assert result.pages_received == 7
    assert result.index_min is not None and result.index_max >= result.index_min
    assert result.session_min == 1 and result.session_max == 1
    assert "no new page for" in result.stop_reason


def _client_and_device(tmp_path):
    from test_capture_replay import FAKE_ADDRESS, FakeDevice, device_stream

    raw, _ = device_stream()
    return FAKE_ADDRESS, FakeDevice(raw)


def test_download_saves_during_the_download_not_only_at_the_end(tmp_path, monkeypatch):
    import asyncio

    from pendant.ble_client import PendantClient
    from pendant.sync_state import SyncState

    address, device = _client_and_device(tmp_path)
    state = SyncState(path=tmp_path / "state.json")
    saves = []
    real_save = SyncState.save
    monkeypatch.setattr(SyncState, "save", lambda self: (saves.append(len(self)), real_save(self))[1])

    async def go():
        client = PendantClient(address, log=lambda m: None)
        client.download_idle_timeout = 0.2
        await client.attach_transport(device)
        await client.sync_time()
        result = await client.sync_recordings(state, recordings_dir=tmp_path / "rec", save_every_pages=1)
        await client.disconnect()
        return result

    result = asyncio.run(go())

    assert len(saves) >= 2, "state must be saved mid-download as well as at the end"
    assert saves[0] < saves[-1] == 7
    assert result.pages_received == 7 and result.pages_new == 7
    # a recording is never split across files by a mid-download save
    assert len(list((tmp_path / "rec").rglob("*.opus"))) == 2


def test_interrupted_download_keeps_every_page_received(tmp_path):
    import asyncio
    import contextlib

    from pendant.ble_client import PendantClient
    from pendant.sync_state import SyncState

    address, device = _client_and_device(tmp_path)
    state_path = tmp_path / "state.json"
    state = SyncState(path=state_path)

    async def go():
        client = PendantClient(address, log=lambda m: None)
        client.download_idle_timeout = 30  # would wait long: we interrupt instead
        await client.attach_transport(device)
        await client.sync_time()
        task = asyncio.ensure_future(
            client.sync_recordings(state, recordings_dir=tmp_path / "rec")
        )
        for _ in range(100):
            await asyncio.sleep(0.05)
            if len(client._download_pages) == 7:
                break
        task.cancel()  # like Ctrl+C or a dropped connection mid-download
        with contextlib.suppress(asyncio.CancelledError):
            await task
        await client.disconnect()

    asyncio.run(go())

    reloaded = SyncState(path=state_path)  # read back from disk, not from memory
    assert len(reloaded) == 7
    assert len(list((tmp_path / "rec").rglob("*.opus"))) == 2
