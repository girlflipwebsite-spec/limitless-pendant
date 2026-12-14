"""verify_backup / `verify-backup` / the GUI's "Check my backup" button.

All read-only and hardware-free: the tests build real saved recordings with
the same code sync uses (RecordingAssembler + save_recording) in a temp dir.
"""

import time
from datetime import datetime
from pathlib import Path

from click.testing import CliRunner

from pendant import backup_check, config, opus_decoder, protocol, webapp
from pendant.audio_store import DownloadedPage, RecordingAssembler, save_recording
from pendant.backup_check import verify_backup
from pendant.cli import cli
from pendant.opus_decoder import DecodeStats
from pendant.protocol import ChunkInfo, FlashPageAudio
from pendant.sync_state import PageKey, SyncState

TS = 1_800_000_000_000


def _page(session, run, seq, opus=b"\xb8" * 20, encrypted=0):
    audio = FlashPageAudio(
        absolute_timestamp_ms=TS + seq * 1000,
        boot_uptime_ms=0,
        opus_data=opus,
        encrypted_bytes=encrypted,
        chunks=[ChunkInfo(0, 0, len(opus), encrypted > 0)],
    )
    return DownloadedPage(session=session, run=run, seq=seq, index=seq, audio=audio)


def _sync(tmp_path, pages, save=True):
    """What a real sync does: remember every page, save the recordings."""
    state = SyncState(tmp_path / "sync_state.json")
    assembler = RecordingAssembler()
    for page in pages:
        assembler.add_page(page)
        state.mark_seen(page.key)
    state.save()
    saved = []
    if save:
        for rec in assembler.finish():
            saved.append(save_recording(rec, base_dir=tmp_path / "recordings", downloaded_at=datetime(2027, 1, 15)))
    return state, tmp_path / "recordings", saved


def test_complete_backup_is_ok(tmp_path):
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0), _page(1, 1, 1), _page(2, 1, 0)])

    report = verify_backup(state, rec_dir)

    assert report.ok
    assert len(report.verified_groups) == 2
    assert report.pages_verified == 3
    assert report.bytes_verified == 60
    assert "RESULT: backup is complete" in report.summary_lines()[-1]


def test_page_remembered_but_never_saved_is_a_problem(tmp_path):
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0), _page(1, 1, 1)])
    state.mark_seen(PageKey(1, 1, 7))  # crash between "seen" and "saved"

    report = verify_backup(state, rec_dir)

    assert not report.ok
    assert "1 of 3 downloaded page(s) not found" in report.problem_groups[0].problems[0]


def test_missing_audio_file_is_a_problem(tmp_path):
    state, rec_dir, saved = _sync(tmp_path, [_page(1, 1, 0)])
    Path(saved[0]["opus_path"]).unlink()

    report = verify_backup(state, rec_dir)

    assert not report.ok
    assert "audio file is missing" in report.problem_groups[0].problems[0]


def test_truncated_audio_file_is_a_problem(tmp_path):
    state, rec_dir, saved = _sync(tmp_path, [_page(1, 1, 0)])
    Path(saved[0]["opus_path"]).write_bytes(b"\xb8" * 5)

    report = verify_backup(state, rec_dir)

    assert not report.ok
    assert "size is 5 bytes, expected 20" in report.problem_groups[0].problems[0]


def test_encrypted_recording_is_never_counted_as_backed_up(tmp_path):
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0, opus=b"", encrypted=30)])

    report = verify_backup(state, rec_dir)

    assert not report.ok
    assert report.pages_verified == 0
    assert "encrypted" in report.problem_groups[0].problems[0]


def test_nothing_downloaded_yet_is_not_ok(tmp_path):
    report = verify_backup(SyncState(tmp_path / "none.json"), tmp_path / "recordings")

    assert not report.ok
    assert "Run Sync first" in report.summary_lines()[-1]


def test_unreadable_metadata_is_reported_not_crashed_on(tmp_path):
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0)])
    (rec_dir / "2027-01-15" / "broken.json").write_text("{not json")

    report = verify_backup(state, rec_dir)

    assert report.ok  # the real recording is still fine
    assert report.unreadable_metadata == ["2027-01-15/broken.json"]


def test_decode_check_passes_and_fails(tmp_path, monkeypatch):
    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0), _page(2, 1, 0)])

    monkeypatch.setattr(opus_decoder, "decode_opus_bytes", lambda data: (b"pcm", DecodeStats(frame_count=4)))
    ok = verify_backup(state, rec_dir, decode=True)
    assert ok.ok and ok.decode_checked
    (tmp_path / "decode_ok.json").unlink()  # forget what decoded fine, so the bad decoder is really used

    monkeypatch.setattr(opus_decoder, "decode_opus_bytes", lambda data: (b"", DecodeStats(frame_count=0)))
    bad = verify_backup(state, rec_dir, decode=True)
    assert not bad.ok
    assert "no audio frames could be decoded" in bad.problem_groups[0].problems[0]


def test_decode_unavailable_is_said_out_loud_not_faked(tmp_path, monkeypatch):
    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    state, rec_dir, _ = _sync(tmp_path, [_page(1, 1, 0)])

    def no_libopus(data):
        raise RuntimeError("Could not load the Opus audio library")

    monkeypatch.setattr(opus_decoder, "decode_opus_bytes", no_libopus)
    report = verify_backup(state, rec_dir, decode=True)

    assert report.ok  # file + size checks still passed
    assert not report.decode_checked  # but we do NOT claim audio was decoded
    assert "Audio check skipped" in "\n".join(report.summary_lines())


def _use_tmp_data(monkeypatch, tmp_path):
    monkeypatch.setattr(config, "SYNC_STATE_PATH", tmp_path / "sync_state.json")
    monkeypatch.setattr(config, "RECORDINGS_DIR", tmp_path / "recordings")


def test_cli_exit_codes(tmp_path, monkeypatch):
    _use_tmp_data(monkeypatch, tmp_path)
    _state, _rec_dir, saved = _sync(tmp_path, [_page(1, 1, 0)])

    good = CliRunner().invoke(cli, ["verify-backup", "--no-decode"])
    assert good.exit_code == 0, good.output
    assert "backup is complete" in good.output

    Path(saved[0]["opus_path"]).unlink()
    bad = CliRunner().invoke(cli, ["verify-backup", "--no-decode"])
    assert bad.exit_code == 1
    assert "NOT proven complete" in bad.output


def _wait_for_job(client, job_id, timeout=5.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        data = client.get(f"/jobs/{job_id}").get_json()
        if data["status"] != "running":
            return data
        time.sleep(0.05)
    raise TimeoutError(job_id)


def test_gui_backup_check_route(tmp_path, monkeypatch):
    _use_tmp_data(monkeypatch, tmp_path)
    _sync(tmp_path, [_page(1, 1, 0), _page(1, 1, 1)])
    monkeypatch.setattr(opus_decoder, "decode_opus_bytes", lambda data: (b"pcm", DecodeStats(frame_count=2)))
    client = webapp.app.test_client()

    started = client.post("/backup/check").get_json()
    job = _wait_for_job(client, started["job_id"])

    assert job["status"] == "done", job
    assert job["result"]["ok"] is True
    assert job["result"]["pages_verified"] == 2
    assert any("backup is complete" in line for line in job["result"]["lines"])


def test_gui_free_storage_needs_typed_erase_and_never_clears_everything(monkeypatch, tmp_path):
    monkeypatch.setattr(webapp, "RECORDINGS_DIR", tmp_path)
    client = webapp.app.test_client()

    # Without the typed word nothing starts.
    assert "error" in client.post("/free/start", data={"count": "1"}).get_json()
    assert "error" in client.post("/free/start", data={"count": "1", "confirm": "erase"}).get_json()
    assert "error" in client.post("/free/start", data={"count": "-3", "confirm": "ERASE"}).get_json()
    # Automatic deleting cannot be switched on without the typed word either.
    r = client.post("/auto/settings", data={"auto_delete": "1", "auto_sync": "1", "interval_min": "30"})
    assert "error" in r.get_json()
    # The only delete route is the guarded one; no clear-all / reset route exists.
    for rule in webapp.app.url_map.iter_rules():
        assert not any(w in rule.rule.lower() for w in ("clear", "reset", "rekey", "firmware")), rule.rule


def test_backup_check_never_touches_the_device():
    source = Path(backup_check.__file__).read_text()
    assert "ble_client" not in source and "bleak" not in source
    # and the command allowlist is still exactly the four read-safe commands
    assert protocol.ALLOWED_COMMANDS == frozenset(
        {"get_device_info", "get_device_status", "set_current_time", "download_flash_pages"}
    )


def test_files_that_already_decoded_are_not_decoded_again(tmp_path, monkeypatch):
    from pendant import backup_check, config, opus_decoder
    import json

    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    rec = tmp_path / "recordings" / "2026-12-01"
    rec.mkdir(parents=True)
    (rec / "a.opus").write_bytes(b"x" * 10)
    (rec / "a.json").write_text(json.dumps({"session": 1, "run": 1, "page_count": 1, "opus_bytes": 10}))

    class FakeState:
        def keys(self):
            from types import SimpleNamespace
            return [SimpleNamespace(session=1, run=1, seq=0)]

    calls = []

    class Stats:
        frame_count = 5

    def fake_decode(data):
        calls.append(1)
        return b"", Stats()

    monkeypatch.setattr(opus_decoder, "decode_opus_bytes", fake_decode)
    for _ in range(2):
        report = backup_check.verify_backup(FakeState(), tmp_path / "recordings", decode=True)
        assert report.ok
    assert len(calls) == 1
