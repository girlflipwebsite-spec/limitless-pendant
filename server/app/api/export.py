from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import current_user
from app.core.storage import Storage, get_storage
from app.db.session import get_db
from app.models import User
from app.services import exporter
from app.services.timeutil import get_tz, parse_local
from app.workers.queue import enqueue_export

router = APIRouter(tags=["export"])


def _job_out(job, storage: Storage) -> dict:
    out = {
        "id": job.id,
        "status": job.status,
        "format": job.format,
        "error": job.error,
        "downloadUrl": None,
    }
    if job.status == "ready" and job.result_key:
        out["downloadUrl"] = storage.signed_url(job.result_key, exporter.export_filename(job))
    return out


@router.api_route("/export", methods=["GET", "POST"], status_code=202)
def create_export(
    start: str,
    end: str,
    format: str = "md",
    timezone: str = "UTC",
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    """Start an export job. `start`/`end`: YYYY-MM-DD (end is inclusive for a
    bare date) or an ISO datetime, read in `timezone`."""
    tz = get_tz(timezone)
    start_dt = parse_local(start, tz)
    end_dt = parse_local(end, tz)
    if len(end) == 10:  # a bare end date means "through the end of that day"
        from datetime import timedelta

        end_dt = end_dt + timedelta(days=1)
    job = exporter.create_job(
        db, user, int(start_dt.timestamp() * 1000), int(end_dt.timestamp() * 1000), format, timezone
    )
    enqueue_export(job.id)
    db.refresh(job)
    return _job_out(job, storage)


@router.get("/export/{job_id}")
def export_status(
    job_id: str,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    return _job_out(exporter.get_job(db, user, job_id), storage)
