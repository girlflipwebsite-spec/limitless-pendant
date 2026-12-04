import json
import os
import zipfile
from datetime import datetime

import pytest

from pendant.fixture_pack import PackError, newest_fixture, pack


def make_fixture(root, name, *, captured=7, filtered=True, with_meta=True):
    d = root / name
    d.mkdir(parents=True)
    (d / "notifications.jsonl").write_text('{"t_ms": 0, "hex": "00"}\n')
    (d / "expected.json").write_text("{}")
    if with_meta:
        (d / "meta.json").write_text(
            json.dumps({"pages_captured": captured, "filtered_to_new_pages_only": filtered})
        )
    return d


def make_logs(logs, n):
    logs.mkdir(parents=True, exist_ok=True)
    for i in range(n):
        f = logs / f"2026120{i}_sync.log"
        f.write_text(f"log {i}")
        os.utime(f, (1_800_000_000 + i, 1_800_000_000 + i))


def names(zip_path):
    return sorted(zipfile.ZipFile(zip_path).namelist())


def test_packs_newest_fixture_and_newest_three_logs(tmp_path):
    fx, logs, out = tmp_path / "fx", tmp_path / "logs", tmp_path / "out"
    make_fixture(fx, "20261201_100000")
    make_fixture(fx, "20261203_090000")
    make_logs(logs, 5)

    z = pack(out, fx, logs, now=datetime(2026, 12, 3, 9, 30, 0))

    assert z.name == "rememo-test-A-20261203_093000.zip"
    n = names(z)
    assert any("20261203_090000/notifications.jsonl" in x for x in n)
    assert not any("20261201_100000" in x for x in n)  # only the newest fixture
    assert len([x for x in n if x.endswith(".log")]) == 3
    assert any("20261204_sync.log" in x for x in n) and not any("20261200_sync.log" in x for x in n)


def test_refuses_an_unfiltered_capture(tmp_path):
    fx = tmp_path / "fx"
    make_fixture(fx, "20261203_090000", filtered=False)
    with pytest.raises(PackError, match="NOT filtered"):
        pack(tmp_path / "out", fx, tmp_path / "logs")
    assert not (tmp_path / "out").exists() or not list((tmp_path / "out").glob("*.zip"))


def test_refuses_an_empty_capture(tmp_path):
    fx = tmp_path / "fx"
    make_fixture(fx, "20261203_090000", captured=0)
    with pytest.raises(PackError, match="no new recording"):
        pack(tmp_path / "out", fx, tmp_path / "logs")


def test_refuses_an_unfinished_capture_without_meta(tmp_path):
    fx = tmp_path / "fx"
    make_fixture(fx, "20261203_090000", with_meta=False)
    with pytest.raises(PackError, match="did not finish"):
        pack(tmp_path / "out", fx, tmp_path / "logs")


def test_no_capture_at_all(tmp_path):
    with pytest.raises(PackError, match="No capture found"):
        pack(tmp_path / "out", tmp_path / "missing", tmp_path / "logs")
    assert newest_fixture(tmp_path / "missing") is None


def test_works_with_no_logs_folder(tmp_path):
    fx = tmp_path / "fx"
    make_fixture(fx, "20261203_090000")
    z = pack(tmp_path / "out", fx, tmp_path / "nologs")
    assert any(x.endswith("notifications.jsonl") for x in names(z))
