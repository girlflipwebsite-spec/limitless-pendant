"""python -m app.cli <command>: seed (import local recordings), migrate-check."""

import argparse
import json
import sys
from pathlib import Path

from app.core.storage import get_storage
from app.db.session import db_session
from app.schemas.ingest import IngestMetadata
from app.services import auth as auth_service
from app.services import ingest
from app.services.errors import Conflict
from app.workers.queue import enqueue_recording


def seed(directory: Path, email: str, password: str, mac: str) -> int:
    """Import recordings saved by the Mac tool (data/recordings/<date>/*.opus + .json)
    through the same ingest path the apps use. The Mac tool did not keep per-page
    sequence numbers, so seeded pages get negative synthetic seqs that can never
    collide with real ones."""
    imported = 0
    with db_session() as db:
        try:
            user = auth_service.register(db, email, password)
        except Conflict:
            user = auth_service.login(db, email, password)
        storage = get_storage()
        for opus_path in sorted(directory.glob("*/*.opus")):
            meta_path = opus_path.with_suffix(".json")
            if not meta_path.exists():
                print(f"skip {opus_path.name}: no metadata sidecar")
                continue
            m = json.loads(meta_path.read_text())
            start_ms = m.get("recording_start_ms")
            if not start_ms:
                print(f"skip {opus_path.name}: no synced timestamp")
                continue
            pages = max(int(m.get("page_count") or 1), 1)
            seed_id = int(start_ms) % 1_000_000_000
            meta = IngestMetadata(
                device_mac=mac,
                session=int(m["session"]),
                run=int(m["run"]),
                page_seqs=[-(seed_id + i + 1) for i in range(pages)],
                first_absolute_timestamp_ms=int(start_ms),
                chunk_offsets=m.get("chunks", []),
            )
            rec, created = ingest.ingest_recording(db, storage, user, meta, opus_path.read_bytes())
            if created and rec:
                enqueue_recording(rec.id)
                imported += 1
            print(f"{'imported' if created else 'already there'}: {opus_path}")
    return imported


def reprocess(only_status: str | None = None) -> int:
    """Run decoding + transcription again for existing recordings (for example after
    changing WHISPER_MODEL). Audio and uploads are untouched; only the transcript is redone."""
    from sqlalchemy import select

    from app.models import Recording
    from app.models.recording import STATUS_QUEUED

    ids = []
    with db_session() as db:
        stmt = select(Recording)
        if only_status:
            stmt = stmt.where(Recording.status == only_status)
        for rec in db.scalars(stmt):
            rec.status = STATUS_QUEUED
            rec.attempts = 0
            rec.error = None
            ids.append(rec.id)
        db.commit()
    for rec_id in ids:
        enqueue_recording(rec_id)
    return len(ids)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="app.cli")
    sub = parser.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("seed", help="import local recordings through the ingest path")
    s.add_argument("--dir", default="../data/recordings")
    s.add_argument("--email", default="demo@example.com")
    s.add_argument("--password", default="demo-password-123")
    s.add_argument("--mac", default="seed-device")
    r = sub.add_parser("reprocess", help="transcribe existing recordings again")
    r.add_argument("--status", default=None, help="only recordings in this status, e.g. failed")
    args = parser.parse_args(argv)
    if args.cmd == "reprocess":
        print(f"{reprocess(args.status)} recordings queued for transcription")
        return 0
    if args.cmd == "seed":
        n = seed(Path(args.dir), args.email, args.password, args.mac)
        print(f"{n} recordings imported")
    return 0


if __name__ == "__main__":
    sys.exit(main())
