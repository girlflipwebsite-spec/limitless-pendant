"""Page map + dry-run plan for freeing Pendant space. No hardware, and the plan
code must have no way to send anything to a device."""

import inspect

from pendant import free_storage
from pendant.backup_check import BackupReport, GroupReport
from pendant.page_index import PageIndexMap
from pendant.sync_state import PageKey, SyncState


def _setup(tmp_path, pages, bad_groups=()):
    state = SyncState(path=tmp_path / "state.json")
    page_map = PageIndexMap(tmp_path / "page_index.json")
    groups = {}
    for index, (s, r, q) in enumerate(pages):
        key = PageKey(s, r, q)
        page_map.record(index, key, "addr")
        state.mark_seen(key)
        groups.setdefault((s, r), GroupReport(s, r)).pages_seen += 1
    for g in groups.values():
        g.pages_saved = g.pages_seen
    report = BackupReport(groups=list(groups.values()))
    for s, r in bad_groups:
        groups[(s, r)].problems.append("bad")
    return state, page_map, report


def test_page_map_round_trips(tmp_path):
    m = PageIndexMap(tmp_path / "p.json")
    m.record(3, PageKey(1, 2, 9), "A")
    m.save()
    again = PageIndexMap(tmp_path / "p.json")
    assert again.key_at(3) == PageKey(1, 2, 9) and again.key_at(4) is None
    assert again.device_address == "A" and len(again) == 1


def test_all_verified_pages_are_safe(tmp_path):
    state, pmap, report = _setup(tmp_path, [(1, 1, 0), (1, 1, 1), (2, 1, 0)])
    plan = free_storage.plan_free_storage(report, state, pmap, {"total": 10, "free": 0, "oldest": 0, "newest": 3, "session": 2})
    assert plan.safe_indexes == [0, 1, 2] and plan.safe_prefix == 3 and plan.all_pages_accounted_for


def test_failed_recording_blocks_its_pages_and_breaks_the_prefix(tmp_path):
    state, pmap, report = _setup(tmp_path, [(1, 1, 0), (2, 1, 0), (2, 1, 1)], bad_groups=[(1, 1)])
    plan = free_storage.plan_free_storage(report, state, pmap, {"total": 10, "free": 0, "oldest": 0, "newest": 3, "session": 2})
    assert plan.safe_indexes == [1, 2]
    assert plan.safe_prefix == 0  # page 0 (the oldest) is not proven safe
    assert plan.blocked["belongs to a recording that failed the backup check"] == [0]


def test_unmapped_and_unsaved_pages_are_never_safe(tmp_path):
    state, pmap, report = _setup(tmp_path, [(1, 1, 0), (1, 1, 1)])
    pmap.record(2, PageKey(9, 9, 9), "addr")  # mapped but never saved
    plan = free_storage.plan_free_storage(report, state, pmap, {"total": 10, "free": 0, "oldest": 0, "newest": 4, "session": 2})
    assert plan.safe_indexes == [0, 1]
    assert plan.blocked["never saved on this computer"] == [2]
    assert plan.blocked["no record of which page this was (needs a fresh Sync)"] == [3]


def test_no_page_map_means_nothing_is_safe(tmp_path):
    state, _pmap, report = _setup(tmp_path, [(1, 1, 0)])
    empty = PageIndexMap(tmp_path / "other.json")
    plan = free_storage.plan_free_storage(report, state, empty, {"total": 10, "free": 0, "oldest": 0, "newest": 5, "session": 2})
    assert plan.safe_indexes == [] and any("no page map" in n.lower() for n in plan.notes)


def test_stale_map_is_flagged(tmp_path):
    state, pmap, report = _setup(tmp_path, [(1, 1, 0), (1, 1, 1)])
    plan = free_storage.plan_free_storage(report, state, pmap, {"total": 10, "free": 0, "oldest": 0, "newest": 5, "session": 2})
    assert any("changed since" in n for n in plan.notes)


def test_planning_code_cannot_send_anything_to_a_device():
    src = inspect.getsource(free_storage)
    code = "\n".join(line for line in src.splitlines() if not line.strip().startswith(("#", '"')))
    for forbidden in ("ble_client", "PendantClient", "create_command", "write_gatt", "delete_flash_page"):
        assert forbidden not in code


def test_sync_records_which_device_index_held_which_page(tmp_path):
    from test_capture_replay import FakeDevice, device_stream, run_sync

    raw, _ = device_stream()
    run_sync(FakeDevice(raw), tmp_path, capture=False)
    pmap = PageIndexMap(tmp_path / "page_index.json")
    state = SyncState(path=tmp_path / "live_state.json")
    assert len(state) == 7
    # This scripted device reuses indexes 0..2 for two different recordings.
    # Such an index must never be trusted; the one unambiguous index (3) is.
    assert pmap.conflicts() == [0, 1, 2]
    assert [pmap.key_at(i) for i in (0, 1, 2)] == [None, None, None]
    assert pmap.key_at(3) is not None and pmap.key_at(3).as_str() in {k.as_str() for k in state.keys()}


def test_a_new_download_replaces_the_old_map(tmp_path):
    m = PageIndexMap(tmp_path / "p.json")
    m.record(1, PageKey(1, 1, 1))
    m.record(1, PageKey(2, 2, 2))  # conflict
    m.begin_download()
    m.record(1, PageKey(3, 3, 3))
    assert m.conflicts() == [] and m.key_at(1) == PageKey(3, 3, 3)
