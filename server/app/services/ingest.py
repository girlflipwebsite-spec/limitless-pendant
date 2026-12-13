import json
from datetime import UTC, datetime

from sqlalchemy import select, tuple_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.storage import Storage
from app.models import Device, Page, Recording, User
from app.models.recording import STATUS_QUEUED
from app.schemas.ingest import CheckRequest, IngestMetadata, PageKeyIn
from app.services.errors import Conflict, ServiceError, TooLarge

MAX_UPLOAD_BYTES = 200 * 1024 * 1024


def _get_device(db: Session, user: User, mac: str) -> Device | None:
    return db.scalar(select(Device).where(Device.user_id == user.id, Device.mac == mac))


def _get_or_create_device(db: Session, user: User, mac: str, name: str | None) -> Device:
    device = _get_device(db, user, mac)
    if device is None:
        device = Device(user_id=user.id, mac=mac, name=name or "Pendant")
        db.add(device)
        db.flush()
    elif name:
        device.name = name
    device.last_seen = datetime.now(UTC)
    return device


def _known_seqs(db: Session, device_id: str, session: int, run: int, seqs: list[int]) -> set[int]:
    if not seqs:
        return set()
    rows = db.scalars(
        select(Page.seq).where(
            Page.device_id == device_id,
            Page.session == session,
            Page.run == run,
            Page.seq.in_(seqs),
        )
    )
    return set(rows)


def check_pages(db: Session, user: User, req: CheckRequest) -> list[PageKeyIn]:
    """Return the page keys the server does not know yet (the client uploads only those)."""
    device = _get_device(db, user, req.device_mac)
    if device is None:
        return list(req.pages)
    wanted = {(p.session, p.run, p.seq) for p in req.pages}
    known: set[tuple[int, int, int]] = set()
    keys = sorted(wanted)
    for i in range(0, len(keys), 500):  # keep the IN clause small
        chunk = keys[i : i + 500]
        rows = db.execute(
            select(Page.session, Page.run, Page.seq).where(
                Page.device_id == device.id,
                tuple_(Page.session, Page.run, Page.seq).in_(chunk),
            )
        )
        known.update((s, r, q) for s, r, q in rows)
    return [p for p in req.pages if (p.session, p.run, p.seq) not in known]


def ingest_recording(
    db: Session, storage: Storage, user: User, meta: IngestMetadata, opus: bytes
) -> tuple[Recording | None, bool]:
    """Store one uploaded run of pages. Returns (recording, created).

    Idempotent by device + session + run + seq: re-uploading pages the server
    already has returns the existing recording with created=False. A partial
    overlap is a 409: the client should call /ingest/check and send only the
    unknown pages.
    """
    if not opus:
        raise ServiceError("Empty audio payload")
    if len(opus) > MAX_UPLOAD_BYTES:
        raise TooLarge("Upload too large")
    seqs = sorted(set(meta.page_seqs))
    if len(seqs) != len(meta.page_seqs):
        raise ServiceError("page_seqs contains duplicates")

    device = _get_or_create_device(db, user, meta.device_mac, meta.device_name)
    known = _known_seqs(db, device.id, meta.session, meta.run, seqs)
    if known:
        if len(known) == len(seqs):
            existing = db.scalar(
                select(Recording)
                .join(Page, Page.recording_id == Recording.id)
                .where(
                    Page.device_id == device.id,
                    Page.session == meta.session,
                    Page.run == meta.run,
                    Page.seq == seqs[0],
                )
            )
            db.commit()
            return existing, False
        raise Conflict(
            "Some pages were already uploaded. Send only the unknown pages (see /ingest/check).",
            known_seqs=sorted(known),
        )

    rec = Recording(
        user_id=user.id,
        device_id=device.id,
        session=meta.session,
        run=meta.run,
        first_seq=seqs[0],
        first_absolute_timestamp_ms=meta.first_absolute_timestamp_ms,
        page_count=len(seqs),
        status=STATUS_QUEUED,
    )
    db.add(rec)
    db.flush()
    base = f"{user.id}/recordings/{rec.id}"
    rec.opus_key = f"{base}/raw.opus"
    storage.put_bytes(rec.opus_key, opus, "audio/opus")
    storage.put_bytes(
        f"{base}/meta.json",
        json.dumps(
            {
                "device_mac": meta.device_mac,
                "session": meta.session,
                "run": meta.run,
                "page_seqs": seqs,
                "first_absolute_timestamp_ms": meta.first_absolute_timestamp_ms,
                "chunk_offsets": meta.chunk_offsets,
            }
        ).encode(),
        "application/json",
    )
    for seq in seqs:
        db.add(
            Page(
                device_id=device.id,
                session=meta.session,
                run=meta.run,
                seq=seq,
                recording_id=rec.id,
            )
        )
    try:
        db.commit()
    except IntegrityError:
        # A concurrent identical upload won the race: drop our copy, return theirs.
        db.rollback()
        storage.delete(f"{base}/raw.opus")
        storage.delete(f"{base}/meta.json")
        existing = db.scalar(
            select(Recording)
            .join(Page, Page.recording_id == Recording.id)
            .where(
                Page.device_id == device.id,
                Page.session == meta.session,
                Page.run == meta.run,
                Page.seq == seqs[0],
            )
        )
        return existing, False
    return rec, True
