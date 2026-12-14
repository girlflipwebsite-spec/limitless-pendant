import pytest

from pendant import automation, config, uploader, webapp


@pytest.fixture(autouse=True)
def data_dir(monkeypatch, tmp_path):
    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    return tmp_path


def test_defaults_are_all_off():
    s = automation.load_settings()
    assert s["auto_sync"] is False and s["auto_delete"] is False


def test_auto_delete_needs_typed_erase():
    with pytest.raises(ValueError):
        automation.update_settings(auto_sync=True, interval_min=30, auto_delete=True, confirm="yes")
    s = automation.update_settings(auto_sync=True, interval_min=30, auto_delete=True, confirm="ERASE")
    assert s["auto_delete"] and s["auto_delete_enabled_at"]
    # staying on does not need the word again; turning off clears it
    automation.update_settings(auto_sync=True, interval_min=30, auto_delete=True)
    off = automation.update_settings(auto_sync=True, interval_min=30, auto_delete=False)
    assert off["auto_delete"] is False and off["auto_delete_enabled_at"] is None


def test_interval_has_a_minimum():
    assert automation.update_settings(auto_sync=True, interval_min=1, auto_delete=False)["interval_min"] == 5


def test_blockers(monkeypatch):
    monkeypatch.setattr(uploader, "load_config", lambda: None)
    assert any("not set up" in b for b in automation.auto_delete_blockers({}))
    assert automation.auto_delete_blockers({"any_encrypted": True, "upload_failed": 2})
    monkeypatch.setattr(uploader, "load_config", lambda: object())
    monkeypatch.setattr(uploader, "pending_recordings", lambda: [1, 2])
    assert any("not uploaded" in b for b in automation.auto_delete_blockers({}))


def test_free_route_passes_count(monkeypatch):
    seen = {}

    def fake_start(fn, key=None, params=None):
        seen["params"] = params
        return "job1", True

    monkeypatch.setattr(webapp, "start_job", fake_start)
    c = webapp.app.test_client()
    assert c.post("/free/start", data={"count": "1", "confirm": "ERASE"}).get_json()["job_id"] == "job1"
    assert seen["params"] == {"count": "1"}
    c.post("/free/start", data={"count": "all", "confirm": "ERASE"})
    assert seen["params"] == {"count": "all"}


def test_auto_settings_route_roundtrip():
    c = webapp.app.test_client()
    assert c.post("/auto/settings", data={"auto_sync": "1", "interval_min": "15"}).get_json() == {"ok": True}
    d = c.get("/auto/status").get_json()
    assert d["auto_sync"] and d["interval_min"] == 15 and d["auto_delete"] is False


def test_phone_info_uses_lan_address_not_localhost(monkeypatch):
    monkeypatch.setattr(uploader, "load_config",
                        lambda: uploader.UploadConfig(api_url="http://localhost:8000", api_key="rm_x"))
    monkeypatch.setattr(webapp, "_lan_ip", lambda: "192.168.1.9")
    d = webapp.app.test_client().get("/phone/info").get_json()
    assert d["server_url"] == "http://192.168.1.9:8000" and d["api_key"] == "rm_x"


def test_pendant_routes_refuse_while_the_pendant_is_busy(monkeypatch):
    monkeypatch.setattr(webapp, "_pendant_busy", lambda: True)
    c = webapp.app.test_client()
    assert "busy" in c.post("/pendant/status").get_json()["error"]
    assert "busy" in c.post("/pendant/scan").get_json()["error"]


def test_pendant_card_is_on_the_page_and_scan_never_saves():
    page = webapp.app.test_client().get("/").data.decode()
    assert "Check connection" in page and "Find nearby Pendants" in page
    import inspect
    assert "save_pendant_address" not in inspect.getsource(webapp.pendant_scan_route)


def test_runner_retries_soon_when_the_pendant_was_not_reachable():
    import time
    from pendant import automation

    settings = {"auto_sync": True, "interval_min": 30}
    r = automation.AutoRunner(lambda s: setattr(r, "retry_soon", True))
    r.retry_soon = False
    r.last_run = time.time()
    r.run_cycle(settings)
    # same arithmetic as the loop
    r.last_run = time.time() - settings["interval_min"] * 60 + automation.RETRY_SEC
    assert 0 < r.next_run_in(settings) <= automation.RETRY_SEC


def test_overview_route_and_status_memory(tmp_path, monkeypatch):
    from pendant import config, webapp

    monkeypatch.setattr(config, "DATA_DIR", tmp_path)
    client = webapp.app.test_client()

    empty = client.get("/overview")
    assert empty.status_code == 200 and empty.get_json()["storage"] is None

    webapp._remember_status({"free": 25, "total": 100})
    seen = client.get("/overview").get_json()
    assert seen["storage"]["free"] == 25 and seen["storage"]["total"] == 100


def test_timing_text_shows_where_the_time_went():
    from pendant import webapp

    assert webapp._timing_text({"download_s": 132, "upload_s": 14}) == " (download 2m 12s, upload 14s)"
    assert webapp._timing_text({"download_s": 9}) == " (download 9s)"
    assert webapp._timing_text({}) == ""
