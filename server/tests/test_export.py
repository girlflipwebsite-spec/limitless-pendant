import io
import json
import wave
from datetime import UTC, datetime

from tests.conftest import upload


def ms(d, h):
    return int(datetime(2026, 12, d, h, tzinfo=UTC).timestamp() * 1000)


def seed(client, auth):
    upload(client, auth, session=1, seqs=(0,), ts=ms(1, 9))
    upload(client, auth, session=2, seqs=(0,), ts=ms(1, 10))
    upload(client, auth, session=3, seqs=(0,), ts=ms(3, 9))


def export(client, auth, **params):
    r = client.get("/v1/export", headers=auth, params=params)
    assert r.status_code == 202, r.text
    job = client.get(f"/v1/export/{r.json()['id']}", headers=auth).json()
    return job


def download(client, job):
    assert job["status"] == "ready", job
    return client.get(job["downloadUrl"].replace("http://testserver", ""))


def test_markdown_range_with_day_headings(client, auth):
    seed(client, auth)
    job = export(client, auth, start="2026-12-01", end="2026-12-03", format="md")
    text = download(client, job).text
    assert text.startswith("# Transcript for 2026-12-01 to 2026-12-03")
    assert "## 2026-12-01" in text and "## 2026-12-03" in text and "## 2026-12-02" not in text
    assert "**[09:00:00]** hello from the test" in text


def test_txt_and_json_and_timezone(client, auth):
    seed(client, auth)
    txt = download(client, export(client, auth, start="2026-12-01", end="2026-12-01", format="txt"))
    assert "=== 2026-12-01 ===" in txt.text and "[10:00:01] second sentence here" in txt.text
    js = download(client, export(client, auth, start="2026-12-01", end="2026-12-03", format="json"))
    data = json.loads(js.text)
    assert [d["date"] for d in data["days"]] == ["2026-12-01", "2026-12-03"]
    tokyo = download(
        client,
        export(
            client, auth, start="2026-12-01", end="2026-12-01", format="txt", timezone="Asia/Tokyo"
        ),
    )
    assert "[18:00:00]" in tokyo.text  # 09:00 UTC is 18:00 in Tokyo


def test_wav_export_joins_clips_with_one_second_gap(client, auth):
    seed(client, auth)
    job = export(client, auth, start="2026-12-01", end="2026-12-01", format="wav")
    wav = download(client, job)
    with wave.open(io.BytesIO(wav.content)) as w:
        seconds = w.getnframes() / w.getframerate()
    assert 4.5 < seconds < 6.5  # two ~2 s clips plus a 1 s gap


def test_export_with_nothing_in_range_fails_cleanly(client, auth):
    job = export(client, auth, start="2026-01-01", end="2026-01-02", format="md")
    assert job["status"] == "failed" and "No ready recordings" in job["error"]


def _get(client, auth, **params):
    return client.get("/v1/export", headers=auth, params=params)


def test_export_validation_and_isolation(client, auth, auth2):
    seed(client, auth)
    assert _get(client, auth, start="2026-12-01", end="2026-12-02", format="pdf").status_code == 400
    assert _get(client, auth, start="2026-12-05", end="2026-12-01").status_code == 400
    assert _get(client, auth, start="2026-01-01", end="2026-12-01").status_code == 400  # 62-day cap
    job_id = _get(client, auth, start="2026-12-01", end="2026-12-01").json()["id"]
    assert client.get(f"/v1/export/{job_id}", headers=auth2).status_code == 404
    other = export(client, auth2, start="2026-12-01", end="2026-12-03", format="md")
    assert other["status"] == "failed"  # user 2 has no recordings


def test_download_audio_window(client, auth):
    seed(client, auth)
    r = client.get(
        "/v1/download-audio", headers=auth, params={"startMs": ms(1, 9), "endMs": ms(1, 11)}
    )
    assert r.status_code == 200 and r.content[:4] == b"OggS"
    assert (
        client.get(
            "/v1/download-audio", headers=auth, params={"startMs": ms(1, 9), "endMs": ms(1, 12)}
        ).status_code
        == 400
    )  # 3 h
    assert (
        client.get(
            "/v1/download-audio", headers=auth, params={"startMs": ms(1, 9), "endMs": ms(1, 9)}
        ).status_code
        == 400
    )
    assert (
        client.get(
            "/v1/download-audio", headers=auth, params={"startMs": ms(5, 9), "endMs": ms(5, 10)}
        ).status_code
        == 404
    )
    inside = client.get(
        "/v1/download-audio", headers=auth, params={"startMs": ms(1, 9), "endMs": ms(1, 9) + 500}
    )
    assert inside.status_code == 200  # a window can start inside a recording


def test_lifelog_audio_wav_for_phones(client, auth, auth2):
    seed(client, auth)
    first = client.get("/v1/lifelogs", headers=auth, params={"date": "2026-12-01", "timezone": "UTC"})
    lid = first.json()["data"]["lifelogs"][0]["id"]
    r = client.get(f"/v1/lifelogs/{lid}/audio.wav", headers=auth)
    assert r.status_code == 200 and r.content[:4] == b"RIFF" and r.headers["content-type"] == "audio/wav"
    with wave.open(io.BytesIO(r.content)) as w:
        assert w.getnchannels() == 1 and w.getframerate() == 16000
    # Someone else's recording is invisible.
    assert client.get(f"/v1/lifelogs/{lid}/audio.wav", headers=auth2).status_code == 404
    assert client.get(f"/v1/lifelogs/{lid}/audio.wav").status_code == 401
