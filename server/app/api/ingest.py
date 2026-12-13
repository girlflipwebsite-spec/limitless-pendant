import json

from fastapi import APIRouter, Depends, File, Form, UploadFile
from pydantic import ValidationError
from sqlalchemy.orm import Session

from app.api.deps import current_user
from app.core.storage import Storage, get_storage
from app.db.session import get_db
from app.models import User
from app.schemas.ingest import CheckRequest, CheckResponse, IngestMetadata, IngestResponse
from app.services import ingest as svc
from app.services.errors import ServiceError
from app.workers.queue import enqueue_recording

router = APIRouter(prefix="/ingest", tags=["ingest"])


@router.post("/check", response_model=CheckResponse)
def check(body: CheckRequest, user: User = Depends(current_user), db: Session = Depends(get_db)):
    return CheckResponse(unknown=svc.check_pages(db, user, body))


@router.post("/recordings", response_model=IngestResponse)
async def upload(
    metadata: str = Form(..., description="JSON, see IngestMetadata"),
    audio: UploadFile = File(..., description="raw opus bytes"),
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
    storage: Storage = Depends(get_storage),
):
    try:
        meta = IngestMetadata.model_validate(json.loads(metadata))
    except (json.JSONDecodeError, ValidationError) as exc:
        raise ServiceError(f"Invalid metadata: {exc}") from None
    data = await audio.read(svc.MAX_UPLOAD_BYTES + 1)
    rec, created = svc.ingest_recording(db, storage, user, meta, data)
    if created and rec is not None:
        enqueue_recording(rec.id)
    return IngestResponse(
        recording_id=rec.id if rec else None,
        status="queued" if created else "duplicate",
        duplicate=not created,
    )
