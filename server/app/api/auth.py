from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import current_user
from app.db.session import get_db
from app.models import User
from app.schemas.auth import (
    ApiKeyCreate,
    ApiKeyCreated,
    ApiKeyOut,
    Credentials,
    RefreshRequest,
    TokenPair,
)
from app.services import auth as svc

router = APIRouter()


@router.post("/auth/register", response_model=TokenPair, status_code=201, tags=["auth"])
def register(body: Credentials, db: Session = Depends(get_db)):
    user = svc.register(db, body.email, body.password)
    return svc.token_pair(user.id)


@router.post("/auth/login", response_model=TokenPair, tags=["auth"])
def login(body: Credentials, db: Session = Depends(get_db)):
    user = svc.login(db, body.email, body.password)
    return svc.token_pair(user.id)


@router.post("/auth/refresh", response_model=TokenPair, tags=["auth"])
def refresh(body: RefreshRequest, db: Session = Depends(get_db)):
    return svc.refresh(db, body.refresh_token)


@router.get("/api-keys", response_model=list[ApiKeyOut], tags=["api-keys"])
def list_keys(user: User = Depends(current_user), db: Session = Depends(get_db)):
    return svc.list_api_keys(db, user)


@router.post("/api-keys", response_model=ApiKeyCreated, status_code=201, tags=["api-keys"])
def create_key(
    body: ApiKeyCreate, user: User = Depends(current_user), db: Session = Depends(get_db)
):
    row, full = svc.create_api_key(db, user, body.name)
    return ApiKeyCreated(
        id=row.id,
        name=row.name,
        prefix=row.prefix,
        created_at=row.created_at,
        revoked_at=row.revoked_at,
        key=full,
    )


@router.delete("/api-keys/{key_id}", status_code=204, tags=["api-keys"])
def revoke_key(key_id: str, user: User = Depends(current_user), db: Session = Depends(get_db)):
    svc.revoke_api_key(db, user, key_id)
