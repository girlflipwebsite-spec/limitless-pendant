"""All settings come from environment variables (see .env.example)."""

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str = "sqlite:///./dev.db"
    redis_url: str = "redis://localhost:6379/0"
    # "redis": enqueue to RQ. "inline": run jobs in-process (tests, quick dev).
    queue_mode: str = "redis"

    environment: str = "development"  # "production" refuses weak secrets
    secret_key: str = "change-me-in-production"
    access_token_minutes: int = 15
    refresh_token_days: int = 30
    cors_origins: str = ""  # comma separated

    # Object storage. "s3" (MinIO locally, any S3 endpoint in production) or "local".
    storage_backend: str = "s3"
    s3_endpoint_url: str = "http://localhost:9000"
    # Endpoint the browser/phone can reach, for signed URLs. Defaults to s3_endpoint_url.
    s3_public_endpoint_url: str = ""
    s3_access_key: str = ""
    s3_secret_key: str = ""
    s3_bucket: str = "rememo"
    s3_region: str = "us-east-1"
    local_storage_dir: str = "./storage"
    public_base_url: str = "http://localhost:8000"
    signed_url_seconds: int = 300

    whisper_model: str = "small"
    whisper_language: str = "en"  # "auto" to detect per recording
    job_max_retries: int = 3

    rate_limit_per_minute: int = 180

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
