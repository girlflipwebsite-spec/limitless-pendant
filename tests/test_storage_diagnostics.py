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
