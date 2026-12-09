"""Date range export: transcript (md/txt/json) or one joined WAV."""

import json
from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.storage import Storage
from app.models import ExportJob, Recording, User
from app.models.recording import STATUS_READY
from app.services import audio_range
from app.services.errors import NotFound, ServiceError
from app.services.timeutil import get_tz, to_iso

FORMATS = {
    "md": "text/markdown",
    "txt": "text/plain",
    "json": "application/json",
    "wav": "audio/wav",
}
MAX_RANGE_DAYS = 62


def create_job(db: Session, user: User, start_ms: int, end_ms: int, fmt: str, tz: str) -> ExportJob:
    if fmt not in FORMATS:
        raise ServiceError(f"format must be one of {', '.join(FORMATS)}")
    if end_ms <= start_ms:
        raise ServiceError("end must be after start")
    if end_ms - start_ms > MAX_RANGE_DAYS * 86400 * 1000:
        raise ServiceError(f"Export range is limited to {MAX_RANGE_DAYS} days")
    get_tz(tz)
    job = ExportJob(user_id=user.id, start_ms=start_ms, end_ms=end_ms, format=fmt, timezone=tz)
    db.add(job)
    db.commit()
    return job


def get_job(db: Session, user: User, job_id: str) -> ExportJob:
    job = db.scalar(select(ExportJob).where(ExportJob.id == job_id, ExportJob.user_id == user.id))
    if job is None:
        raise NotFound("Export not found")
    return job


def _ready_in_range(db: Session, user_id: str, start_ms: int, end_ms: int) -> list[Recording]:
    ts = Recording.first_absolute_timestamp_ms
    return list(
        db.scalars(
            select(Recording)
            .where(
                Recording.user_id == user_id,
                Recording.status == STATUS_READY,
                ts >= start_ms,
                ts < end_ms,
            )
            .options(selectinload(Recording.segments))
            .order_by(ts.asc())
        )
    )


def _clock(ms: int, tz) -> str:
    return to_iso(ms, tz)[11:19]


def render_transcript(recs: list[Recording], fmt: str, tz_name: str) -> str:
    tz = get_tz(tz_name)
    days: dict[str, list[Recording]] = {}
    for r in recs:
        days.setdefault(to_iso(r.first_absolute_timestamp_ms, tz)[:10], []).append(r)
    dates = sorted(days)
    if fmt == "json":
        payload = {
            "start_date": dates[0] if dates else None,
            "end_date": dates[-1] if dates else None,
            "days": [
                {
                    "date": d,
                    "recordings": [
                        {
                            "id": r.id,
                            "start_iso": to_iso(r.first_absolute_timestamp_ms, tz),
                            "segments": [
                                {
                                    "timestamp_iso": to_iso(
                                        r.first_absolute_timestamp_ms + s.start_ms, tz
                                    ),
                                    "start_ms": s.start_ms,
                                    "end_ms": s.end_ms,
                                    "text": s.text,
                                }
                                for s in r.segments
                            ],
                        }
                        for r in days[d]
                    ],
                }
                for d in dates
            ],
        }
        return json.dumps(payload, indent=2)
    lines: list[str] = []
    if fmt == "md":
        lines += [f"# Transcript for {dates[0]} to {dates[-1]}" if dates else "# Transcript", ""]
    for d in dates:
        lines += [f"## {d}", ""] if fmt == "md" else [f"=== {d} ==="]
        for r in days[d]:
            if fmt == "md":
                lines += [f"### {_clock(r.first_absolute_timestamp_ms, tz)}", ""]
            for s in r.segments:
                ts = _clock(r.first_absolute_timestamp_ms + s.start_ms, tz)
                lines.append(f"**[{ts}]** {s.text}" if fmt == "md" else f"[{ts}] {s.text}")
            if fmt == "md":
                lines.append("")
        if fmt == "txt":
            lines.append("")
    return "\n".join(lines)


def run_export(db: Session, storage: Storage, job_id: str) -> None:
    job = db.get(ExportJob, job_id)
    if job is None or job.status == "ready":
        return
    job.status = "processing"
    job.attempts += 1
    job.error = None
    db.commit()
    try:
        user = db.get(User, job.user_id)
        key = f"{job.user_id}/exports/{job.id}.{job.format}"
        if job.format == "wav":
            path = audio_range.temp_path(".wav")
            try:
                audio_range.build_audio_file(
                    db, storage, user, job.start_ms, job.end_ms, "wav", path
                )
                storage.put_file(key, path, FORMATS["wav"])
            finally:
                path.unlink(missing_ok=True)
        else:
            recs = _ready_in_range(db, job.user_id, job.start_ms, job.end_ms)
            if not recs:
                raise NotFound("No ready recordings in this range")
            text = render_transcript(recs, job.format, job.timezone)
            storage.put_bytes(key, text.encode(), FORMATS[job.format])
        job.result_key = key
        job.status = "ready"
        job.completed_at = datetime.now(UTC)
        db.commit()
    except (NotFound, ServiceError) as exc:
        db.rollback()
        job = db.get(ExportJob, job_id)
        job.status = "failed"
        job.error = exc.message
        db.commit()
    except Exception as exc:
        db.rollback()
        job = db.get(ExportJob, job_id)
        job.status = "failed"
        job.error = f"{type(exc).__name__}: {exc}"[:2000]
        db.commit()
        raise


def export_filename(job: ExportJob) -> str:
    tz = get_tz(job.timezone)
    a = to_iso(job.start_ms, tz)[:10]
    b = to_iso(job.end_ms - 1, tz)[:10]
    span = a if a == b else f"{a}_to_{b}"
    return f"rememo-{span}.{job.format}"
