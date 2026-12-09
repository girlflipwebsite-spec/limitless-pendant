import logging

from fastapi import APIRouter, FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api import auth, export, ingest, lifelogs, media
from app.core.config import get_settings
from app.services.errors import ServiceError

logging.basicConfig(level=logging.INFO)


def create_app() -> FastAPI:
    settings = get_settings()
    if settings.environment == "production" and (
        settings.secret_key == "change-me-in-production" or len(settings.secret_key) < 32
    ):
        raise RuntimeError("Set SECRET_KEY to a random string of at least 32 characters")
    app = FastAPI(title="Rememo AI API", version="0.1.0")

    if settings.cors_origin_list:
        app.add_middleware(
            CORSMiddleware,
            allow_origins=settings.cors_origin_list,
            allow_methods=["*"],
            allow_headers=["*"],
        )

    @app.exception_handler(ServiceError)
    async def service_error(_: Request, exc: ServiceError):
        body = {"error": exc.code, "message": exc.message, **exc.extra}
        headers = {"Retry-After": str(exc.extra["retryAfter"])} if "retryAfter" in exc.extra else {}
        return JSONResponse(body, status_code=exc.status_code, headers=headers)

    v1 = APIRouter(prefix="/v1")
    for module in (auth, ingest, lifelogs, export, media):
        v1.include_router(module.router)

    @v1.get("/health", tags=["health"])
    def health_v1():
        return {"status": "ok"}

    app.include_router(v1)

    @app.get("/health", include_in_schema=False)
    def health():
        return {"status": "ok"}

    return app


app = create_app()
