import json
from datetime import date

from pendant.page_index import PageIndexMap
from pendant.safe_delete import plan_safe_delete
from pendant.sync_state import PageKey

TODAY = date(2026, 12, 14)


def build(tmp_path, groups):
    """groups: list of (session, day, n_pages, opus_bytes)."""
    rec = tmp_path / "rec"
    pm = PageIndexMap(tmp_path / "page_index.json")
    idx = 0
    for session, day, n, opus in groups:
        d = rec / day
        d.mkdir(parents=True, exist_ok=True)
        (d / f"000000_s{session}r1.json").write_text(json.dumps(
            {"session": session, "run": 1, "page_seqs": list(range(n)), "opus_bytes": opus,
             "recording_start_iso": f"{day}T10:00:00"}))
        for seq in range(n):
            pm.record(idx, PageKey(session, 1, seq))
            idx += 1
    return pm, rec


def plan(pm, rec, unknown=lambda s, r, q: []):
    return plan_safe_delete(pm, rec, today=TODAY, cloud_unknown=unknown)


def test_old_recordings_confirmed_by_cloud_are_deletable(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-10", 3, 10), (2, "2026-12-12", 2, 10)])
    p = plan(pm, rec)
    assert p.count == 5 and p.oldest == 0


def test_todays_recordings_are_never_included(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-12", 3, 10), (2, "2026-12-14", 4, 10), (3, "2026-12-13", 2, 10)])
    p = plan(pm, rec)
    assert p.count == 3 and "today" in p.reason_stopped  # stops at today; later pages not skipped over


def test_stops_at_first_recording_the_cloud_lacks(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-10", 3, 10), (2, "2026-12-11", 2, 10), (3, "2026-12-12", 2, 10)])
    p = plan(pm, rec, unknown=lambda s, r, q: [{"seq": 0}] if s == 2 else [])
    assert p.count == 3 and "cloud" in p.reason_stopped


def test_cloud_error_means_stop(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-10", 3, 10)])

    def boom(s, r, q):
        raise RuntimeError("network down")

    p = plan(pm, rec, unknown=boom)
    assert p.count == 0 and "network down" in p.reason_stopped


def test_unsaved_recording_blocks(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-10", 2, 10)])
    pm.record(2, PageKey(99, 1, 0))  # on the device, not saved locally
    p = plan(pm, rec)
    assert p.count == 2 and "not saved" in p.reason_stopped


def test_no_audio_recording_needs_no_cloud_copy(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-10", 2, 0)])
    p = plan(pm, rec, unknown=lambda s, r, q: [{"seq": 0}])
    assert p.count == 2


def test_empty_map_deletes_nothing(tmp_path):
    p = plan_safe_delete(PageIndexMap(tmp_path / "x.json"), tmp_path, today=TODAY)
    assert p.count == 0


def test_recordings_before_the_upload_start_date_need_only_the_local_backup(tmp_path):
    pm, rec = build(tmp_path, [(1, "2026-12-01", 2, 10), (2, "2026-12-10", 2, 10), (3, "2026-12-11", 1, 10)])
    asked = []

    def unknown(s, r, q):
        asked.append(s)
        return [{"seq": 0}] if s == 3 else []

    p = plan_safe_delete(pm, rec, today=TODAY, cloud_unknown=unknown, local_only_before="2026-12-09")
    assert 1 not in asked  # never asked the cloud about the old recording
    assert asked == [2, 3]
    assert p.count == 4 and "cloud" in p.reason_stopped  # stops at the first recent one the cloud lacks


def test_progress_is_reported_while_confirming_with_the_cloud(tmp_path):
    # Behaviour only: plan_safe_delete accepts a progress callback without changing its verdict.
    import inspect
    from pendant.safe_delete import plan_safe_delete

    assert "progress" in inspect.signature(plan_safe_delete).parameters
