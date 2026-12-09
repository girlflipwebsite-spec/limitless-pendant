"""Object storage behind one small interface. Audio is private: the only way
to read it is a short-lived signed URL (S3 presign, or an HMAC-signed URL for
the local backend used in tests and quick dev)."""

import time
from pathlib import Path
from typing import Protocol
from urllib.parse import quote

from app.core.config import Settings, get_settings
from app.core.security import sign_media


class Storage(Protocol):
    def put_bytes(
        self, key: str, data: bytes, content_type: str = "application/octet-stream"
    ) -> None: ...
    def put_file(
        self, key: str, path: Path, content_type: str = "application/octet-stream"
    ) -> None: ...
    def get_bytes(self, key: str) -> bytes: ...
    def delete(self, key: str) -> None: ...
    def signed_url(self, key: str, filename: str | None = None) -> str: ...


class LocalStorage:
    def __init__(self, root: Path, settings: Settings):
        self.root = root
        self.settings = settings
        self.root.mkdir(parents=True, exist_ok=True)

    def _path(self, key: str) -> Path:
        path = (self.root / key).resolve()
        if self.root.resolve() not in path.parents:
            raise ValueError("bad storage key")
        return path

    def put_bytes(self, key, data, content_type="application/octet-stream"):
        path = self._path(key)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)

    def put_file(self, key, path, content_type="application/octet-stream"):
        self.put_bytes(key, Path(path).read_bytes(), content_type)

    def get_bytes(self, key):
        return self._path(key).read_bytes()

    def delete(self, key):
        self._path(key).unlink(missing_ok=True)

    def signed_url(self, key, filename=None):
        expires = int(time.time()) + self.settings.signed_url_seconds
        sig = sign_media(key, expires)
        base = self.settings.public_base_url.rstrip("/")
        url = f"{base}/v1/media/{quote(key)}?expires={expires}&sig={sig}"
        return url + (f"&filename={quote(filename)}" if filename else "")


class S3Storage:
    def __init__(self, settings: Settings):
        import boto3
        from botocore.config import Config

        self.settings = settings
        cfg = Config(signature_version="s3v4", s3={"addressing_style": "path"})
        common = {
            "aws_access_key_id": settings.s3_access_key,
            "aws_secret_access_key": settings.s3_secret_key,
            "region_name": settings.s3_region,
            "config": cfg,
        }
        self._client = boto3.client("s3", endpoint_url=settings.s3_endpoint_url, **common)
        public = settings.s3_public_endpoint_url or settings.s3_endpoint_url
        # Signing happens locally, so it can use the public host the browser sees.
        self._signer = boto3.client("s3", endpoint_url=public, **common)
        self.bucket = settings.s3_bucket

    def ensure_bucket(self) -> None:
        from botocore.exceptions import ClientError

        try:
            self._client.head_bucket(Bucket=self.bucket)
        except ClientError:
            self._client.create_bucket(Bucket=self.bucket)

    def put_bytes(self, key, data, content_type="application/octet-stream"):
        self._client.put_object(Bucket=self.bucket, Key=key, Body=data, ContentType=content_type)

    def put_file(self, key, path, content_type="application/octet-stream"):
        self._client.upload_file(
            str(path), self.bucket, key, ExtraArgs={"ContentType": content_type}
        )

    def get_bytes(self, key):
        return self._client.get_object(Bucket=self.bucket, Key=key)["Body"].read()

    def delete(self, key):
        self._client.delete_object(Bucket=self.bucket, Key=key)

    def signed_url(self, key, filename=None):
        params = {"Bucket": self.bucket, "Key": key}
        if filename:
            params["ResponseContentDisposition"] = f'attachment; filename="{filename}"'
        return self._signer.generate_presigned_url(
            "get_object", Params=params, ExpiresIn=self.settings.signed_url_seconds
        )


_storage: Storage | None = None


def get_storage() -> Storage:
    global _storage
    if _storage is None:
        s = get_settings()
        if s.storage_backend == "local":
            _storage = LocalStorage(Path(s.local_storage_dir), s)
        else:
            s3 = S3Storage(s)
            s3.ensure_bucket()
            _storage = s3
    return _storage


def set_storage(storage: Storage | None) -> None:
    """For tests."""
    global _storage
    _storage = storage
