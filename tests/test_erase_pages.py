"""Deleting the oldest pages of a full Pendant: every safeguard, tested against
a fake device. No Bluetooth, no real Pendant."""

import asyncio
import json

import pytest

from pendant import erase_pages
from pendant.backup_check import BackupReport, GroupReport
from pendant.proto_loader import pb
from pendant.protocol import ALLOWED_COMMANDS, ERASE_CONFIRMATION, PendantProtocol
from pendant.sync_state import PageKey, SyncState


class FakeClient:
    """Stands in for PendantClient. behaviour: works | refills | ignores | shifts | lag.
    "refills" is the real red Pendant: it records again at once, so every freed
    page is taken by a new one (free stays 0, newest grows)."""

    def __init__(self, total=100, used=10, behaviour="works"):
        self.pages = {"total": total, "free": total - used, "oldest": 0, "newest": used, "session": 5}
        self.behaviour = behaviour
        self.deleted = []
        self._pending = 0

    async def get_status(self):
        if self.behaviour == "lag" and self._pending:
            self._pending -= 1
            if self._pending == 0:
                self.pages["free"] += 1
                self.pages["oldest"] += 1
        return {"storage_pages": dict(self.pages)}

    async def delete_page(self, index, confirm):
        assert confirm == ERASE_CONFIRMATION
        self.deleted.append(index)
        if self.behaviour == "works":
            self.pages["free"] += 1
            self.pages["oldest"] += 1
        elif self.behaviour == "refills":
            self.pages["oldest"] += 1
            self.pages["newest"] += 1
        elif self.behaviour == "shifts":
            self.pages["free"] += 1
            self.pages["newest"] -= 1
        elif self.behaviour == "lag":
            self._pending = 2


def make_state(tmp_path, pages=10):
    state = SyncState(path=tmp_path / "state.json")
    for i in range(pages):
        state.mark_seen(PageKey(1, 1, i))
    return state


def make_report(pages=10, empty=0, decoded=True, bad=False):
    groups = [GroupReport(1, 1, pages_seen=pages - empty, pages_saved=pages - empty, files=1)]
    if empty:
        groups.append(GroupReport(0, 1, pages_seen=empty, pages_saved=empty, problems=["x.json: recorded with no audio bytes"]))
    if bad:
        groups[0].problems.append("x.opus: audio file is missing")
    return BackupReport(groups=groups, decode_checked=decoded)


def run(coro):
    return asyncio.run(coro)


def delete(tmp_path, client, count, report=None, state=None):
    return run(
        erase_pages.delete_oldest_pages(
            client,
            count,
            report=report or make_report(),
            sync_state=state if state is not None else make_state(tmp_path),
            proof_path=tmp_path / "erase_proof.json",
            log=lambda m: None,
            settle_timeout=0.2,
        )
    )


def test_one_page_works_and_writes_a_proof(tmp_path):
    client = FakeClient()
    result = delete(tmp_path, client, 1)
    assert result.ok and result.deleted == 1 and client.deleted == [0]
    proof = json.loads((tmp_path / "erase_proof.json").read_text())
    assert proof["ok"] is True and proof["oldest_advanced"] is True


def test_batch_refuses_without_a_successful_single_page_proof(tmp_path):
    client = FakeClient()
    result = delete(tmp_path, client, 5)
    assert result.problems and client.deleted == []
    assert any("ONE page first" in p for p in result.problems)


def test_batch_runs_after_a_proof_and_deletes_oldest_first(tmp_path):
    client = FakeClient()
    assert delete(tmp_path, client, 1).ok
    result = delete(tmp_path, client, 5)
    assert result.ok and client.deleted == [0, 1, 2, 3, 4, 5]
    assert client.pages["free"] == 90 + 6


def test_a_pendant_that_records_again_refills_freed_pages_and_that_is_fine(tmp_path):
    # Real behaviour seen on the red Pendant: free stays 0, newest keeps growing.
    client = FakeClient(total=10, behaviour="refills", used=10)
    assert delete(tmp_path, client, 1).ok
    result = delete(tmp_path, client, 5)
    assert result.ok and client.deleted == [0, 1, 2, 3, 4, 5]
    assert client.pages["free"] == 0 and client.pages["newest"] == 16 and client.pages["oldest"] == 6


def test_never_deletes_pages_that_are_not_backed_up_even_when_the_count_looks_right(tmp_path):
    # The device holds 10 pages (oldest 6..newest 16) but only 10 keys are
    # remembered: pages 10..15 are NEW and not backed up. Count alone would pass.
    client = FakeClient(behaviour="refills", used=10)
    client.pages.update(oldest=6, newest=16)
    assert delete(tmp_path, client, 1).ok  # page 6 is below 10
    result = delete(tmp_path, client, 4)  # would reach page 10: the first unbacked page
    assert client.deleted == [6] and any("not backed up" in p for p in result.problems)
    assert delete(tmp_path, client, 3).ok  # pages 7, 8, 9: still below 10
    assert client.deleted == [6, 7, 8, 9]


def test_device_that_does_not_free_the_page_stops_after_one_and_blocks_batches(tmp_path):
    client = FakeClient(behaviour="ignores")
    result = delete(tmp_path, client, 1)
    assert not result.ok and "oldest page was" in result.stopped_reason
    assert json.loads((tmp_path / "erase_proof.json").read_text())["ok"] is False
    again = delete(tmp_path, client, 3)
    assert client.deleted == [0] and again.problems  # nothing more was deleted


def test_shifting_page_numbers_stop_immediately(tmp_path):
    client = FakeClient(behaviour="shifts")
    result = delete(tmp_path, client, 1)
    assert result.stopped_reason and not result.ok and client.deleted == [0]


def test_a_slow_device_is_waited_for(tmp_path):
    client = FakeClient(behaviour="lag")
    result = delete(tmp_path, client, 1)
    assert result.ok and client.pages["free"] == 91 and client.pages["oldest"] == 1


def test_failed_backup_blocks_everything(tmp_path):
    client = FakeClient()
    result = delete(tmp_path, client, 1, report=make_report(bad=True))
    assert client.deleted == [] and any("failed the backup check" in p for p in result.problems)


def test_unproven_audio_check_blocks_everything(tmp_path):
    client = FakeClient()
    result = delete(tmp_path, client, 1, report=make_report(decoded=False))
    assert client.deleted == [] and any("audio check" in p for p in result.problems)


def test_pages_we_never_downloaded_block_everything(tmp_path):
    client = FakeClient(used=10)
    result = delete(tmp_path, client, 1, state=make_state(tmp_path, pages=0))
    assert client.deleted == [] and any("not backed up" in p for p in result.problems)


def test_empty_audio_recordings_do_not_block_but_are_counted(tmp_path):
    report = make_report(pages=10, empty=3)
    assert erase_pages.empty_page_count(report) == 3
    result = delete(tmp_path, FakeClient(), 1, report=report)
    assert result.ok


def test_limits(tmp_path):
    assert delete(tmp_path, FakeClient(), erase_pages.MAX_BATCH + 1).problems
    assert delete(tmp_path, FakeClient(used=2), 3).problems
    assert delete(tmp_path, FakeClient(used=0), 1).problems


# --- the protocol keeps the destructive command fenced off ---------------------
def test_delete_is_not_in_the_allowlist_and_create_command_refuses_it():
    assert "delete_flash_page" not in ALLOWED_COMMANDS
    with pytest.raises(ValueError):
        PendantProtocol().create_command("delete_flash_page", page_index=0)
    with pytest.raises(ValueError):
        PendantProtocol().create_command("clear_pendant_storage")


def test_delete_command_needs_the_confirmation_and_a_real_index():
    proto = PendantProtocol()
    for bad in (-1, True, "3", 1.5):
        with pytest.raises(ValueError):
            proto.create_delete_page_command(bad, confirm=ERASE_CONFIRMATION)
    with pytest.raises(ValueError):
        proto.create_delete_page_command(3, confirm="yes")

    raw = proto.create_delete_page_command(7, confirm=ERASE_CONFIRMATION)
    env = pb.BLEMessageFromNativeToPendant()
    env.ParseFromString(raw)
    msg = pb.ServerCommandMsg()
    msg.ParseFromString(env.payload)
    assert msg.WhichOneof("content") == "delete_flash_page" and msg.delete_flash_page.page_index == 7


def test_client_delete_page_writes_exactly_one_delete_with_response():
    from pendant.ble_client import PendantClient

    class Wire:
        written = []

        async def write_gatt_char(self, _c, data, response=True):
            self.written.append((bytes(data), response))

    client = PendantClient("addr", log=lambda m: None)
    client._client = Wire()
    with pytest.raises(ValueError):
        run(client.delete_page(4, "no"))
    assert Wire.written == []
    run(client.delete_page(4, ERASE_CONFIRMATION))
    assert len(Wire.written) == 1 and Wire.written[0][1] is True


def test_only_the_erase_module_and_client_can_reach_the_delete_builder():
    import pathlib

    root = pathlib.Path(__file__).resolve().parent.parent / "pendant"
    users = {
        p.name
        for p in root.glob("*.py")
        if "create_delete_page_command" in p.read_text() or ".delete_page(" in p.read_text()
    }
    assert users == {"protocol.py", "ble_client.py", "erase_pages.py"}
    for p in root.glob("*.py"):
        text = p.read_text()
        assert "clear_pendant_storage.CopyFrom" not in text and "factory_reset_pendant.CopyFrom" not in text


# --- big batches: checked every few pages, "all" stops at the backed-up range ---
class CountingClient(FakeClient):
    def __init__(self, *a, drop_index=None, **kw):
        super().__init__(*a, **kw)
        self.status_calls = 0
        self.drop_index = drop_index

    async def get_status(self):
        self.status_calls += 1
        return await super().get_status()

    async def delete_page(self, index, confirm):
        if index == self.drop_index:
            self.deleted.append(index)  # sent, but the device ignored it
            return
        await super().delete_page(index, confirm)


def test_big_batch_checks_the_device_only_every_few_pages(tmp_path):
    client = CountingClient(total=200, used=60, behaviour="works")
    assert delete(tmp_path, client, 1, state=make_state(tmp_path, pages=60)).ok
    before = client.status_calls
    result = delete(tmp_path, client, 50, state=make_state(tmp_path, pages=60))
    assert result.ok and result.deleted == 50 and client.pages["oldest"] == 51
    assert client.status_calls - before < 50  # one up-front read + one every 10 pages


def test_all_deletes_every_backed_up_page_and_nothing_newer(tmp_path):
    client = FakeClient(total=60, used=30, behaviour="refills")
    state = make_state(tmp_path, pages=20)  # only pages 0..19 are backed up
    assert delete(tmp_path, client, 1, state=state).ok
    result = delete(tmp_path, client, None, state=state)
    assert result.ok
    assert client.deleted == list(range(20))  # stops exactly at the backed-up edge
    assert client.pages["oldest"] == 20


def test_a_dropped_delete_is_caught_at_the_next_check_and_redone_from_the_real_oldest(tmp_path):
    client = CountingClient(total=200, used=60, behaviour="works", drop_index=14)
    state = make_state(tmp_path, pages=60)
    assert delete(tmp_path, client, 1, state=state).ok
    result = delete(tmp_path, client, 40, state=state)
    assert result.ok and client.pages["oldest"] == 41
    assert max(client.deleted) < 60  # never beyond the backed-up range


# --- a device that sometimes does not answer a status request -----------------
class FlakyClient(FakeClient):
    def __init__(self, *a, silent_for=0, **kw):
        super().__init__(*a, **kw)
        self.silent_for = silent_for  # next N status requests time out
        self.armed = False

    async def delete_page(self, index, confirm):
        self.armed = True
        await super().delete_page(index, confirm)

    async def get_status(self):
        if self.armed and self.silent_for > 0:
            self.silent_for -= 1
            raise asyncio.TimeoutError()
        return await super().get_status()


@pytest.fixture
def fast_retries(monkeypatch):
    monkeypatch.setattr(erase_pages, "STATUS_RETRY_WAIT_SEC", 0.0)


def test_a_status_request_that_times_out_is_retried(tmp_path, fast_retries):
    client = FlakyClient(total=200, used=60, silent_for=2)
    result = delete(tmp_path, client, 1, state=make_state(tmp_path, pages=60))
    assert result.ok and client.pages["oldest"] == 1


def test_a_device_that_goes_silent_stops_cleanly_instead_of_crashing(tmp_path, fast_retries):
    client = FlakyClient(total=200, used=60, silent_for=99)
    result = delete(tmp_path, client, 1, state=make_state(tmp_path, pages=60))
    assert not result.ok and "stopped answering" in result.stopped_reason
    assert client.deleted == [0]  # nothing else was sent


# --- the Bluetooth link drops in the middle of a long delete ------------------
class DroppingClient(FakeClient):
    """Raises a BleakError-like error once after `drop_after` deletes (the
    link is gone until reconnect()), like the real 'Service Discovery has not
    been performed yet' failure."""

    def __init__(self, *a, drop_after=5, can_reconnect=True, **kw):
        super().__init__(*a, **kw)
        self.drop_after = drop_after
        self.sent = 0
        self.dead = False
        self.reconnects = 0
        if can_reconnect:
            self.reconnect = self._reconnect

    async def _reconnect(self):
        self.reconnects += 1
        self.dead = False
        return True

    async def delete_page(self, index, confirm):
        if self.dead:
            raise RuntimeError("Service Discovery has not been performed yet")
        if self.sent == self.drop_after:
            self.sent += 1
            self.dead = True
            raise RuntimeError("Service Discovery has not been performed yet")
        self.sent += 1
        await super().delete_page(index, confirm)

    async def get_status(self):
        if self.dead:
            raise RuntimeError("Service Discovery has not been performed yet")
        return await super().get_status()


@pytest.fixture
def fast_reconnect(monkeypatch):
    monkeypatch.setattr(erase_pages, "RECONNECT_WAIT_SEC", 0.0)
    monkeypatch.setattr(erase_pages, "STATUS_RETRY_WAIT_SEC", 0.0)


def _proven(tmp_path):
    (tmp_path / "erase_proof.json").write_text('{"ok": true}')


def test_a_dropped_link_is_reconnected_and_the_delete_continues(tmp_path, fast_reconnect):
    client = DroppingClient(total=200, used=60, drop_after=5)
    _proven(tmp_path)
    result = delete(tmp_path, client, 30, state=make_state(tmp_path, pages=60))
    assert result.ok, result.stopped_reason
    assert client.reconnects == 1
    assert client.pages["oldest"] == 30 and result.deleted == 30


def test_a_dropped_link_that_cannot_reconnect_stops_cleanly(tmp_path, fast_reconnect):
    client = DroppingClient(total=200, used=60, drop_after=5, can_reconnect=False)
    _proven(tmp_path)
    result = delete(tmp_path, client, 30, state=make_state(tmp_path, pages=60))
    assert not result.ok and "lost the connection" in result.stopped_reason
    assert client.pages["oldest"] == 5


class PartialClient(FakeClient):
    """Applies only some of the deletes sent in one burst, once (like a busy
    device or a dropped link losing queued writes)."""

    def __init__(self, *a, **kw):
        super().__init__(*a, **kw)
        self.lost_once = False

    async def delete_page(self, index, confirm):
        if index in (14, 15, 16, 17) and not self.lost_once:
            if index == 17:
                self.lost_once = True
            return  # silently not applied
        await super().delete_page(index, confirm)


def test_a_device_that_applied_only_some_deletes_is_continued_from_its_real_oldest(tmp_path):
    client = PartialClient(total=200, used=60)
    (tmp_path / "erase_proof.json").write_text('{"ok": true}')
    result = delete(tmp_path, client, 30, state=make_state(tmp_path, pages=60))
    assert result.ok, result.stopped_reason
    assert client.pages["oldest"] == 30
