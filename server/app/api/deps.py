from dataclasses import dataclass

from fastapi import Depends, Header
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.ratelimit import get_limiter
from app.db.session import get_db
from app.models import User
from app.services import auth as auth_service
from app.services.errors import ServiceError, Unauthorized


class RateLimited(ServiceError):
    status_code = 429
    code = "rate_limited"


@dataclass
class Principal:
    user: User
    subject: str  # rate limit bucket: api key id or user id


def current_principal(
    db: Session = Depends(get_db),
    authorization: str | None = Header(default=None),
    x_api_key: str | None = Header(default=None),
) -> Principal:
    if x_api_key:
        found = auth_service.user_from_api_key(db, x_api_key)
        if found is None:
            raise Unauthorized("Invalid API key")
        user, key = found
        principal = Principal(user, f"key:{key.id}")
    elif authorization and authorization.lower().startswith("bearer "):
        user = auth_service.user_from_access_token(db, authorization[7:].strip())
        if user is None:
            raise Unauthorized("Invalid or expired token")
        principal = Principal(user, f"user:{user.id}")
    else:
        raise Unauthorized("Missing credentials")

    limit = get_settings().rate_limit_per_minute
    result = get_limiter().hit(principal.subject, limit)
    if not result.allowed:
        raise RateLimited("Rate limit exceeded", retryAfter=result.retry_after)
    return principal


def current_user(principal: Principal = Depends(current_principal)) -> User:
    return principal.user
