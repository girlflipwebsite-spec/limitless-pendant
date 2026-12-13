from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core import security
from app.models import ApiKey, User
from app.services.errors import Conflict, NotFound, Unauthorized


def register(db: Session, email: str, password: str) -> User:
    email = email.strip().lower()
    user = User(email=email, password_hash=security.hash_password(password))
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise Conflict("An account with this email already exists") from None
    return user


def login(db: Session, email: str, password: str) -> User:
    user = db.scalar(select(User).where(User.email == email.strip().lower()))
    # Same error for unknown email and wrong password.
    if user is None or not security.verify_password(password, user.password_hash):
        raise Unauthorized("Invalid email or password")
    return user


def token_pair(user_id: str) -> dict:
    return {
        "access_token": security.make_access_token(user_id),
        "refresh_token": security.make_refresh_token(user_id),
    }


def refresh(db: Session, refresh_token: str) -> dict:
    user_id = security.decode_token(refresh_token, "refresh")
    if user_id is None or db.get(User, user_id) is None:
        raise Unauthorized("Invalid refresh token")
    return token_pair(user_id)


def user_from_access_token(db: Session, token: str) -> User | None:
    user_id = security.decode_token(token, "access")
    return db.get(User, user_id) if user_id else None


def user_from_api_key(db: Session, key: str) -> tuple[User, ApiKey] | None:
    row = db.scalar(select(ApiKey).where(ApiKey.key_hash == security.hash_api_key(key)))
    if row is None or row.revoked_at is not None:
        return None
    user = db.get(User, row.user_id)
    return (user, row) if user else None


def create_api_key(db: Session, user: User, name: str) -> tuple[ApiKey, str]:
    full, prefix, key_hash = security.generate_api_key()
    row = ApiKey(user_id=user.id, name=name, prefix=prefix, key_hash=key_hash)
    db.add(row)
    db.commit()
    return row, full


def list_api_keys(db: Session, user: User) -> list[ApiKey]:
    return list(
        db.scalars(
            select(ApiKey).where(ApiKey.user_id == user.id).order_by(ApiKey.created_at.desc())
        )
    )


def revoke_api_key(db: Session, user: User, key_id: str) -> None:
    row = db.scalar(select(ApiKey).where(ApiKey.id == key_id, ApiKey.user_id == user.id))
    if row is None:
        raise NotFound("API key not found")
    if row.revoked_at is None:
        row.revoked_at = datetime.now(UTC)
        db.commit()
