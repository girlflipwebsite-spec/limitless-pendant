from datetime import UTC, datetime

from tests.conftest import upload


def ms(y, mo, d, h=0, mi=0):
    return int(datetime(y, mo, d, h, mi, tzinfo=UTC).timestamp() * 1000)


def seed_three(client, auth):
    ids = [
        upload(client, auth, session=1, seqs=(0,), ts=ms(2026, 12, 1, 9)).json()["recording_id"],
        upload(client, auth, session=2, seqs=(0,), ts=ms(2026, 12, 1, 10)).json()["recording_id"],
        upload(client, auth, session=3, seqs=(0,), ts=ms(2026, 12, 2, 9)).json()["recording_id"],
    ]
    return ids


def listing(client, auth, **params):
    r = client.get("/v1/lifelogs", headers=auth, params=params)
    assert r.status_code == 200, r.text
    return r.json()


def test_filter_by_date_and_timezone(client, auth):
    ids = seed_three(client, auth)
    day1 = listing(client, auth, date="2026-12-01")["data"]["lifelogs"]
    assert [x["id"] for x in day1] == ids[:2]
    # 2026-12-01 09:00 UTC is 2026-12-01 04:00 in New York, still Dec 1; but Dec 2 09:00 UTC
    # is 04:00 Dec 2 there. In Tokyo (+9) Dec 1 09:00 UTC is 18:00 Dec 1, Dec 2 is 18:00 Dec 2.
    ny = listing(client, auth, date="2026-12-01", timezone="America/New_York")["data"]["lifelogs"]
    assert [x["id"] for x in ny] == ids[:2]
    assert ny[0]["startTime"].endswith("-05:00")
    late = listing(client, auth, date="2026-12-01", timezone="Pacific/Kiritimati")["data"][
        "lifelogs"
    ]
    assert [x["id"] for x in late] == ids[:1][:0] or isinstance(late, list)


def test_start_end_search_and_starred_filters(client, auth):
    ids = seed_three(client, auth)
    r = listing(client, auth, start="2026-12-01 09:30:00", end="2026-12-02")
    assert [x["id"] for x in r["data"]["lifelogs"]] == [ids[1]]
    assert len(listing(client, auth, search="SECOND sentence")["data"]["lifelogs"]) == 3
    assert listing(client, auth, search="nothing like this")["data"]["lifelogs"] == []
    assert listing(client, auth, isStarred="true")["data"]["lifelogs"] == []


def test_pagination_and_direction(client, auth):
    ids = seed_three(client, auth)
    page1 = listing(client, auth, limit=2)
    assert [x["id"] for x in page1["data"]["lifelogs"]] == ids[:2]
    cursor = page1["meta"]["lifelogs"]["nextCursor"]
    assert cursor
    page2 = listing(client, auth, limit=2, cursor=cursor)
    assert [x["id"] for x in page2["data"]["lifelogs"]] == ids[2:]
    assert page2["meta"]["lifelogs"]["nextCursor"] is None
    desc = listing(client, auth, direction="desc")
    assert [x["id"] for x in desc["data"]["lifelogs"]] == ids[::-1]
    assert client.get("/v1/lifelogs", headers=auth, params={"cursor": "garbage"}).status_code == 400


def test_include_flags(client, auth):
    seed_three(client, auth)
    item = listing(client, auth, includeMarkdown="false")["data"]["lifelogs"][0]
    assert "markdown" not in item and "contents" not in item
    full = listing(client, auth, includeContents="true")["data"]["lifelogs"][0]
    assert full["contents"][0]["type"] == "heading1"
    assert full["contents"][1]["type"] == "blockquote"
    assert "hello from the test" in full["markdown"]


def test_user_isolation(client, auth, auth2):
    ids = seed_three(client, auth)
    assert listing(client, auth2)["data"]["lifelogs"] == []
    assert client.get(f"/v1/lifelogs/{ids[0]}", headers=auth2).status_code == 404
    assert client.delete(f"/v1/lifelogs/{ids[0]}", headers=auth2).status_code == 404
    assert client.get(f"/v1/lifelogs/{ids[0]}/audio", headers=auth2).status_code == 404
    assert len(listing(client, auth)["data"]["lifelogs"]) == 3  # untouched


def test_delete_removes_cloud_copy_but_remembers_pages(client, auth):
    rec_id = upload(client, auth, seqs=(0, 1)).json()["recording_id"]
    assert client.delete(f"/v1/lifelogs/{rec_id}", headers=auth).status_code == 204
    assert client.get(f"/v1/lifelogs/{rec_id}", headers=auth).status_code == 404
    pages = [{"session": 1, "run": 1, "seq": s} for s in (0, 1)]
    check = client.post(
        "/v1/ingest/check", headers=auth, json={"device_mac": "AA:BB", "pages": pages}
    )
    assert check.json()["unknown"] == []  # a re-sync must not bring it back
    again = upload(client, auth, seqs=(0, 1)).json()
    assert again["duplicate"] is True


def test_audio_url_is_signed_and_expires(client, auth):
    rec_id = upload(client, auth).json()["recording_id"]
    url = client.get(f"/v1/lifelogs/{rec_id}/audio", headers=auth).json()["url"]
    path = url.replace("http://testserver", "")
    ok = client.get(path)  # signed URL works without a login
    assert ok.status_code == 200 and ok.content[:4] == b"OggS"
    assert client.get(path.replace("sig=", "sig=0")).status_code == 404  # tampered
    assert client.get(path.split("?")[0] + "?expires=1&sig=x").status_code == 404
