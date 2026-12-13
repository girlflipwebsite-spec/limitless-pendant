import hashlib
import hmac
import secrets
import time
from datetime import UTC, datetime, timedelta

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError

from app.core.config import get_settings

_hasher = PasswordHasher()
ALGORITHM = "HS256"
API_KEY_PREFIX = "rm_"


def hash_password(password: str) -> str:
    return _hasher.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return _hasher.verify(password_hash, password)
    except (VerificationError, InvalidHashError):
        return False


def _make_token(user_id: str, kind: str, lifetime: timedelta) -> str:
    now = datetime.now(UTC)
    payload = {"sub": user_id, "typ": kind, "iat": now, "exp": now + lifetime}
    return jwt.encode(payload, get_settings().secret_key, algorithm=ALGORITHM)


def make_access_token(user_id: str) -> str:
    return _make_token(user_id, "access", timedelta(minutes=get_settings().access_token_minutes))


def make_refresh_token(user_id: str) -> str:
    return _make_token(user_id, "refresh", timedelta(days=get_settings().refresh_token_days))


def decode_token(token: str, kind: str) -> str | None:
    """Return the user id for a valid token of the given kind, else None."""
    try:
        payload = jwt.decode(token, get_settings().secret_key, algorithms=[ALGORITHM])
    except jwt.PyJWTError:
        return None
    if payload.get("typ") != kind:
        return None
    return payload.get("sub")


def hash_api_key(key: str) -> str:
    # API keys are long random secrets, so a fast hash is fine (not a password).
    return hashlib.sha256(key.encode()).hexdigest()


def generate_api_key() -> tuple[str, str, str]:
    """Return (full_key, prefix, hash). The full key is shown to the user once."""
    secret = secrets.token_urlsafe(32)
    full = f"{API_KEY_PREFIX}{secret}"
    return full, full[:10], hash_api_key(full)


def sign_media(key: str, expires_at: int) -> str:
    msg = f"{key}:{expires_at}".encode()
    return hmac.new(get_settings().secret_key.encode(), msg, hashlib.sha256).hexdigest()


def verify_media(key: str, expires_at: int, signature: str) -> bool:
    if expires_at < int(time.time()):
        return False
    return hmac.compare_digest(sign_media(key, expires_at), signature)
