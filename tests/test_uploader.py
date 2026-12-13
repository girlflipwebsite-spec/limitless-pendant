import json
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

import pytest

from pendant import config, uploader
from pendant.uploader import UploadConfig, UploadState


class FakeServer:
    def __init__(self):
        self.known: set[tuple[int, int, int]] = set()
        self.fail_next = 0  # respond 503 this many times
        self.status = 200
        self.checks: list[dict] = []
        self.uploads: list[dict] = []
        outer = self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *a):
                pass

            def _send(self, code, body):
                data = json.dumps(body).encode()
                self.send_response(code)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)

            def _body(self):
                return self.rfile.read(int(self.headers.get("Content-Length", 0)))

            def do_GET(self):
                self._send(200, {"data": {"lifelogs": []}})

            def do_POST(self):
                body = self._body()
                if self.headers.get("X-API-Key") != "rm_good":
                    return self._send(401, {"detail": "bad key"})
                if outer.fail_next > 0:
                    outer.fail_next -= 1
                    return self._send(503, {"detail": "down"})
                if outer.status != 200:
                    return self._send(outer.status, {"detail": "nope"})
                if self.path == "/v1/ingest/check":
                    req = json.loads(body)
                    outer.checks.append(req)
                    unknown = [p for p in req["pages"]
                               if (p["session"], p["run"], p["seq"]) not in outer.known]
                    return self._send(200, {"unknown": unknown})
                meta = json.loads(body.split(b'name="metadata"\r\n\r\n')[1].split(b"\r\n--")[0])
                outer.uploads.append(meta)
                for s in meta["page_seqs"]:
                    outer.known.add((meta["session"], meta["run"], s))
                self._send(200, {"recording_id": f"rec{len(outer.uploads)}",
                                 "status": "queued", "duplicate": False})

        self.httpd = HTTPServer(("127.0.0.1", 0), Handler)
        self.url = f"http://127.0.0.1:{self.httpd.server_port}"
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()

    def close(self):
        self.httpd.shutdown()


@pytest.fixture
def server():
    s = FakeServer()
    yield s
    s.close()


@pytest.fixture
def env(tmp_path, monkeypatch, server):
    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    monkeypatch.setattr(config, "RECORDINGS_DIR", tmp_path / "recordings")
    monkeypatch.delenv("REMEMO_API_URL", raising=False)
    monkeypatch.delenv("REMEMO_API_KEY", raising=False)
    monkeypatch.setattr(uploader, "_device_id", lambda: "test-device")
    return tmp_path


def make_recording(base, name, session, seqs, start_ms=1_765_000_000_000, **extra):
    day = base / "recordings" / "2026-12-01"
    day.mkdir(parents=True, exist_ok=True)
    (day / f"{name}.opus").write_bytes(b"\x01\x02\x03")
    meta = {"session": session, "run": 1, "page_count": len(seqs), "page_seqs": seqs,
            "recording_start_ms": start_ms, "encrypted_bytes": 0, "chunks": []}
    meta.update(extra)
    (day / f"{name}.json").write_text(json.dumps(meta))


def cfg(server, key="rm_good"):
    return UploadConfig(server.url, key)


def run(server, env, **kw):
    state = UploadState(env / "state.json")
    res = uploader.upload_pending(cfg(server), lambda m: None, sleep=lambda s: None,
                                  state=state, **kw)
    return res, state


def test_uploads_new_recording_and_updates_state(server, env):
    make_recording(env, "090000_s1r1", 1, [0, 1, 2])
    res, _ = run(server, env)
    assert res.uploaded == 1 and not res.failed
    assert server.uploads[0]["page_seqs"] == [0, 1, 2]
    assert server.uploads[0]["device_mac"] == "test-device"
    saved = json.loads((env / "state.json").read_text())
    assert "2026-12-01/090000_s1r1.opus" in saved["uploaded"]
    # rerun is cheap: no network calls at all
    server.checks.clear()
    res2, _ = run(server, env)
    assert res2.uploaded == 0 and res2.already_done == 1 and server.checks == []


def test_pages_the_server_already_knows_are_skipped(server, env):
    make_recording(env, "090000_s1r1", 1, [0, 1])
    server.known |= {(1, 1, 0), (1, 1, 1)}
    res, state = run(server, env)
    assert res.uploaded == 0 and res.already_on_server == 1 and server.uploads == []
    assert "2026-12-01/090000_s1r1.opus" in state.uploaded


def test_retries_transient_errors_then_succeeds(server, env):
    make_recording(env, "090000_s1r1", 1, [0])
    server.fail_next = 2
    sleeps = []
    state = UploadState(env / "state.json")
    res = uploader.upload_pending(cfg(server), lambda m: None, sleep=sleeps.append, state=state)
    assert res.uploaded == 1 and len(sleeps) == 2


def test_gives_up_after_max_attempts_and_keeps_going(server, env):
    make_recording(env, "090000_s1r1", 1, [0])
    server.fail_next = 999
    res, state = run(server, env)
    assert res.uploaded == 0 and len(res.failed) == 1 and "gave up" in res.failed[0][1]
    assert state.uploaded == {} and state.last_error
    server.fail_next = 0  # next run picks it up again
    res2, _ = run(server, env)
    assert res2.uploaded == 1


def test_bad_key_stops_and_explains(server, env):
    make_recording(env, "090000_s1r1", 1, [0])
    make_recording(env, "100000_s2r1", 2, [0])
    state = UploadState(env / "state.json")
    res = uploader.upload_pending(cfg(server, "rm_wrong"), lambda m: None,
                                  sleep=lambda s: None, state=state)
    assert len(res.failed) == 1 and "API key" in res.failed[0][1]  # stopped after the first


def test_skips_unusable_recordings(server, env):
    make_recording(env, "090000_s1r1", 1, [0], encrypted_bytes=10)
    make_recording(env, "100000_s2r1", 2, [0], recording_start_ms=None)
    res, _ = run(server, env)
    assert res.uploaded == 0 and {why for _, why in res.skipped} == {
        "encrypted audio", "no synced timestamp"}


def test_old_recordings_without_page_seqs_get_stable_synthetic_seqs(server, env):
    make_recording(env, "090000_s1r1", 1, [0, 1])
    meta_path = env / "recordings/2026-12-01/090000_s1r1.json"
    meta = json.loads(meta_path.read_text())
    del meta["page_seqs"]
    meta_path.write_text(json.dumps(meta))
    run(server, env)
    seqs = server.uploads[0]["page_seqs"]
    assert seqs == uploader.page_seqs_for(meta) and all(s < 0 for s in seqs)


def test_config_from_env_and_file(env, monkeypatch):
    assert uploader.load_config() is None
    uploader.save_config("https://x.example/", "rm_abc")
    c = uploader.load_config()
    assert (c.api_url, c.api_key) == ("https://x.example", "rm_abc")
    monkeypatch.setenv("REMEMO_API_KEY", "rm_env")
    assert uploader.load_config().api_key == "rm_env"


def test_upload_failure_after_sync_never_raises(server, env, monkeypatch):
    uploader.save_config(server.url, "rm_good")
    monkeypatch.setattr(uploader, "upload_pending",
                        lambda *a, **k: (_ for _ in ()).throw(RuntimeError("boom")))
    lines = []
    assert uploader.safe_upload_after_sync(lines.append) is None
    assert any("safe locally" in line for line in lines)


def test_no_config_means_no_upload_attempt(env):
    assert uploader.safe_upload_after_sync(lambda m: None) is None


def test_status_lines(server, env):
    make_recording(env, "090000_s1r1", 1, [0])
    lines = uploader.status_lines(state=UploadState(env / "state.json"))
    assert "Waiting to upload:        1" in lines
    assert any("not set up" in line for line in lines)


def test_since_and_limit_keep_a_big_backlog_small(server, env):
    for i, day in enumerate(["2026-11-01", "2026-12-01", "2026-12-02", "2026-12-03"]):
        d = env / "recordings" / day
        d.mkdir(parents=True, exist_ok=True)
        (d / f"09000{i}_s{i}r1.opus").write_bytes(b"\x01")
        (d / f"09000{i}_s{i}r1.json").write_text(json.dumps(
            {"session": i, "run": 1, "page_count": 1, "page_seqs": [0],
             "recording_start_ms": 1_765_000_000_000 + i, "encrypted_bytes": 0}))
    res, _ = run(server, env, since="2026-12-01", limit=2)
    assert res.uploaded == 2 and res.before_since == 0
    assert [u["session"] for u in server.uploads] == [3, 2]  # newest first
    res2, _ = run(server, env, since="2026-12-01")
    assert res2.uploaded == 1 and res2.before_since == 1 and res2.already_done == 2


def test_saved_since_is_used_by_default(server, env):
    uploader.save_config(server.url, "rm_good", since="2026-12-02")
    assert uploader.load_config().since == "2026-12-02"
    lines = uploader.status_lines(state=UploadState(env / "state.json"))
    assert any("2026-12-02" in line for line in lines)


def test_only_picks_one_file_even_before_the_saved_start_date(server, env):
    uploader.save_config(server.url, "rm_good", since="2026-12-05")
    make_recording(env, "090000_s1r1", 1, [0])
    make_recording(env, "100000_s2r1", 2, [0])
    state = UploadState(env / "state.json")
    res = uploader.upload_pending(uploader.load_config(), lambda m: None, sleep=lambda s: None,
                                  state=state, only="100000_s2r1")
    assert res.uploaded == 1 and [u["session"] for u in server.uploads] == [2]


def test_huge_chunk_list_is_dropped_so_the_upload_part_stays_small():
    import json as _json

    from pendant.uploader import _multipart

    meta = {"session": 1, "run": 1, "page_seqs": [0], "first_absolute_timestamp_ms": 1,
            "chunk_offsets": [{"time_offset_ms": i, "audio_offset_bytes": i, "audio_byte_length": 9,
                               "is_encrypted": False} for i in range(20000)]}
    body, _ = _multipart(meta, b"x")
    assert b'"chunk_offsets": []' in body
    small, _ = _multipart({**meta, "chunk_offsets": [{"a": 1}]}, b"x")
    assert b'"chunk_offsets": [{"a": 1}]' in small
