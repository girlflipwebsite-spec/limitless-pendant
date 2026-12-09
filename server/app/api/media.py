"""Signed file access for the local storage backend (S3 uses presigned URLs)."""

from fastapi import APIRouter, Depends
from fastapi.responses import Response

from app.core.security import verify_media
from app.core.storage import Storage, get_storage
from app.services.errors import NotFound

router = APIRouter(tags=["media"])
TYPES = {
    ".ogg": "audio/ogg",
    ".wav": "audio/wav",
    ".md": "text/markdown",
    ".txt": "text/plain",
    ".json": "application/json",
}


@router.get("/media/{key:path}")
def media(
    key: str,
    expires: int,
    sig: str,
    filename: str | None = None,
    storage: Storage = Depends(get_storage),
):
    if not verify_media(key, expires, sig):
        raise NotFound("Link expired or invalid")
    try:
        data = storage.get_bytes(key)
    except FileNotFoundError:
        raise NotFound("File not found") from None
    ext = "." + key.rsplit(".", 1)[-1]
    headers = {"Content-Disposition": f'attachment; filename="{filename}"'} if filename else {}
    return Response(data, media_type=TYPES.get(ext, "application/octet-stream"), headers=headers)
