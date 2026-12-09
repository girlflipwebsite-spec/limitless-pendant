"""Read side: list/get/delete recordings as 'lifelogs' (shape mirrors the
official developer API so existing integrations keep working)."""

import base64
from dataclasses import dataclass
from zoneinfo import ZoneInfo

from sqlalchemy import and_, exists, or_, select
from sqlalchemy.orm import Session, selectinload

from app.core.storage import Storage
from app.models import Page, Recording, TranscriptSegment, User
from app.services.errors import NotFound, ServiceError
from app.services.timeutil import day_bounds_ms, get_tz, parse_local, to_iso


@dataclass
class LifelogQuery:
    date: str | None = None
    start: str | None = None
    end: str | None = None
    timezone: str = "UTC"
    search: str | None = None
    is_starred: bool | None = None
    cursor: str | None = None
    limit: int = 10
    direction: str = "asc"
    include_markdown: bool = True
    include_headings: bool = True
    include_contents: bool = False


def _encode_cursor(ts: int, rec_id: str) -> str:
    return base64.urlsafe_b64encode(f"{ts}|{rec_id}".encode()).decode()


def _decode_cursor(cursor: str) -> tuple[int, str]:
    try:
        ts, rec_id = base64.urlsafe_b64decode(cursor.encode()).decode().split("|", 1)
        return int(ts), rec_id
    except Exception:  # noqa: BLE001
        raise ServiceError("Invalid cursor") from None


def title_for(rec: Recording, tz: ZoneInfo) -> str:
    for seg in rec.segments:
        text = seg.text.strip()
        if text:
            return text if len(text) <= 60 else text[:57].rstrip() + "..."
    return f"Conversation {to_iso(rec.first_absolute_timestamp_ms, tz)[11:16]}"


def render_markdown(rec: Recording, tz: ZoneInfo) -> str:
    lines = [f"# {title_for(rec, tz)}", ""]
    for seg in rec.segments:
        ts = to_iso(rec.first_absolute_timestamp_ms + seg.start_ms, tz)[11:19]
        lines.append(f"- **[{ts}]** {seg.text}")
    return "\n".join(lines)


def to_lifelog(rec: Recording, q: LifelogQuery, tz: ZoneInfo) -> dict:
    start = rec.first_absolute_timestamp_ms
    out: dict = {
        "id": rec.id,
        "title": title_for(rec, tz),
        "status": rec.status,
        "isStarred": rec.is_starred,
        "startTime": to_iso(start, tz),
        "endTime": to_iso(start + rec.duration_ms, tz),
        "durationMs": rec.duration_ms,
        "updatedAt": rec.updated_at.isoformat() if rec.updated_at else None,
    }
    if rec.error and rec.status != "ready":
        out["error"] = rec.error
    if q.include_markdown:
        out["markdown"] = render_markdown(rec, tz)
    if q.include_contents:
        contents = []
        if q.include_headings:
            contents.append({"type": "heading1", "content": title_for(rec, tz)})
        for seg in rec.segments:
            contents.append(
                {
                    "type": "blockquote",
                    "content": seg.text,
                    "startTime": to_iso(start + seg.start_ms, tz),
                    "endTime": to_iso(start + seg.end_ms, tz),
                    "startOffsetMs": seg.start_ms,
                    "endOffsetMs": seg.end_ms,
                }
            )
        out["contents"] = contents
    return out


def _range_ms(q: LifelogQuery, tz: ZoneInfo) -> tuple[int | None, int | None]:
    start = end = None
    if q.date:
        start, end = day_bounds_ms(q.date, tz)
    if q.start:
        start = int(parse_local(q.start, tz).timestamp() * 1000)
    if q.end:
        end = int(parse_local(q.end, tz).timestamp() * 1000)
    return start, end


def list_lifelogs(db: Session, user: User, q: LifelogQuery) -> tuple[list[dict], str | None]:
    tz = get_tz(q.timezone)
    if q.direction not in ("asc", "desc"):
        raise ServiceError("direction must be asc or desc")
    limit = max(1, min(q.limit, 100))
    start_ms, end_ms = _range_ms(q, tz)
    ts = Recording.first_absolute_timestamp_ms

    stmt = (
        select(Recording)
        .where(Recording.user_id == user.id)
        .options(selectinload(Recording.segments))
    )
    if start_ms is not None:
        stmt = stmt.where(ts >= start_ms)
    if end_ms is not None:
        stmt = stmt.where(ts < end_ms)
    if q.is_starred is not None:
        stmt = stmt.where(Recording.is_starred == q.is_starred)
    if q.search:
        needle = f"%{q.search.lower()}%"
        stmt = stmt.where(
            exists().where(
                and_(
                    TranscriptSegment.recording_id == Recording.id,
                    TranscriptSegment.text.ilike(needle),
                )
            )
        )
    asc = q.direction == "asc"
    if q.cursor:
        c_ts, c_id = _decode_cursor(q.cursor)
        if asc:
            stmt = stmt.where(or_(ts > c_ts, and_(ts == c_ts, Recording.id > c_id)))
        else:
            stmt = stmt.where(or_(ts < c_ts, and_(ts == c_ts, Recording.id < c_id)))
    order = (ts.asc(), Recording.id.asc()) if asc else (ts.desc(), Recording.id.desc())
    rows = list(db.scalars(stmt.order_by(*order).limit(limit + 1)))
    next_cursor = None
    if len(rows) > limit:
        rows = rows[:limit]
        last = rows[-1]
        next_cursor = _encode_cursor(last.first_absolute_timestamp_ms, last.id)
    return [to_lifelog(r, q, tz) for r in rows], next_cursor


def get_recording(db: Session, user: User, rec_id: str) -> Recording:
    rec = db.scalar(
        select(Recording)
        .where(Recording.id == rec_id, Recording.user_id == user.id)
        .options(selectinload(Recording.segments))
    )
    if rec is None:
        raise NotFound("Lifelog not found")
    return rec


def delete_recording(db: Session, storage: Storage, user: User, rec_id: str) -> None:
    """Deletes the cloud copy only. Page rows stay (recording_id -> NULL) so a
    later sync does not upload the same pages again. Nothing is ever deleted on
    the Pendant."""
    rec = get_recording(db, user, rec_id)
    keys = [rec.opus_key, rec.ogg_key, rec.wav_key]
    base = f"{rec.user_id}/recordings/{rec.id}/meta.json"
    db.query(Page).filter(Page.recording_id == rec.id).update({Page.recording_id: None})
    db.delete(rec)
    db.commit()
    for key in [k for k in keys if k] + [base]:
        storage.delete(key)
