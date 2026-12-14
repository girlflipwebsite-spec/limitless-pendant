from pathlib import Path

from fastapi import APIRouter, Depends, Query
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session
from starlette.background import BackgroundTask

from app.api.deps import current_user
from app.core.storage import Storage, get_storage
from app.db.session import get_db
from app.models import User
from app.models.recording import STATUS_READY
from app.services import audio_range, lifelogs
from app.services.errors import NotFound, ServiceError
from app.services.lifelogs import LifelogQuery

router = APIRouter(tags=["lifelogs"])
MAX_AUDIO_WINDOW_MS = 2 * 3600 * 1000


@router.get("/lifelogs")
def list_lifelogs(
    date: str | None = None,
    start: str | None = None,
    end: str | None = None,
    timezone: str = "UTC",
    search: str | None = None,
    isStarred: bool | None = None,
    cursor: str | None = None,
    limit: int = Query(10, ge=1, le=100),
    direction: str = "asc",
    includeMarkdown: bool = True,
    includeHeadings: bool = True,
    includeContents: bool = False,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    q = LifelogQuery(
        date=date,
        start=start,
        end=end,
        timezone=timezone,
        search=search,
        is_starred=isStarred,
        cursor=cursor,
        limit=limit,
        direction=direction,
        include_markdown=includeMarkdown,
        include_headings=includeHeadings,
        include_contents=includeContents,
    )
    items, next_cursor = lifelogs.list_lifelogs(db, user, q)
    return {
        "data": {"lifelogs": items},
        "meta": {"lifelogs": {"nextCursor": next_cursor, "count": len(items)}},
    }


@router.get("/lifelogs/{lifelog_id}")
def get_lifelog(
    lifelog_id: str,
    timezone: str = "UTC",
    includeMarkdown: bool = True,
    includeHeadings: bool = True,
    includeContents: bool = True,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    rec = lifelogs.get_recording(db, user, lifelog_id)
    q = LifelogQuery(
        timezone=timezone,
        include_markdown=includeMarkdown,
        include_headings=includeHeadings,
        include_contents=includeContents,
    )
    from app.services.timeutil import get_tz

    return {"data": {"lifelog": lifelogs.to_lifelog(rec, q, get_tz(timezone))}}


@router.delete("/lifelogs/{lifelog_id}", status_code=204)
def delete_lifelog(
    lifelog_id: str,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    """Deletes the cloud copy only. Nothing is ever deleted on the Pendant."""
    lifelogs.delete_recording(db, storage, user, lifelog_id)


@router.get("/lifelogs/{lifelog_id}/audio")
def lifelog_audio_url(
    lifelog_id: str,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    """Short-lived signed URL for the recording's Ogg Opus audio (web player)."""
    rec = lifelogs.get_recording(db, user, lifelog_id)
    if rec.status != STATUS_READY or not rec.ogg_key:
        raise NotFound("Audio is not ready yet")
    return {"url": storage.signed_url(rec.ogg_key, f"rememo-{rec.id}.ogg")}


@router.get("/lifelogs/{lifelog_id}/audio.wav")
def lifelog_audio_wav(
    lifelog_id: str,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    """The recording as 16 kHz mono WAV, for phones: iOS cannot play Ogg Opus.
    Sent as a file so players can seek (range requests)."""
    rec = lifelogs.get_recording(db, user, lifelog_id)
    if rec.status != STATUS_READY or not rec.ogg_key:
        raise NotFound("Audio is not ready yet")
    start = rec.first_absolute_timestamp_ms
    out = audio_range.temp_path(".wav")
    try:
        audio_range.build_audio_file(db, storage, user, start, start + max(rec.duration_ms, 1), "wav", out)
    except Exception:
        Path(out).unlink(missing_ok=True)
        raise
    return FileResponse(
        out,
        media_type="audio/wav",
        filename=f"rememo-{rec.id}.wav",
        background=BackgroundTask(lambda: Path(out).unlink(missing_ok=True)),
    )


@router.get("/download-audio")
def download_audio(
    startMs: int,
    endMs: int,
    audioSource: str = "pendant",
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    """Ogg Opus for a time window (max 2 hours), recordings joined back to back."""
    if endMs <= startMs:
        raise ServiceError("endMs must be after startMs")
    if endMs - startMs > MAX_AUDIO_WINDOW_MS:
        raise ServiceError("The time window is limited to 2 hours")
    out = audio_range.temp_path(".ogg")
    try:
        audio_range.build_audio_file(db, storage, user, startMs, endMs, "ogg", out)
    except Exception:
        Path(out).unlink(missing_ok=True)
        raise
    return FileResponse(
        out,
        media_type="audio/ogg",
        filename=f"rememo-{startMs}-{endMs}.ogg",
        background=BackgroundTask(lambda: Path(out).unlink(missing_ok=True)),
    )
