# server/

Rememo AI cloud backend: auth, API keys, ingest, decoding, transcription, the `/v1` API
(lifelogs, audio, export). It never talks to the Pendant and nothing here deletes anything on it.

Stack: FastAPI, SQLAlchemy 2 + Alembic, PostgreSQL, Redis + RQ, S3-compatible storage (MinIO
locally), faster-whisper. It reuses `pendant/opus_decoder.py` and `pendant/transcribe.py` unchanged.

## Run locally (Docker)

```bash
cd server
cp .env.example .env     # defaults work for local dev
docker compose up --build
```

API on http://localhost:8000 (`/v1/health`, docs at `/docs`). Audio is stored in a Docker volume
(`STORAGE_BACKEND=local`). For S3-style storage set `STORAGE_BACKEND=s3` and start with
`docker compose --profile minio up`.
Migrations run automatically when the API starts. The first transcription downloads the Whisper
model (a few minutes, cached in a volume).

## Run without Docker (quick dev)

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
brew install opus ffmpeg
DATABASE_URL=sqlite:///./dev.db QUEUE_MODE=inline STORAGE_BACKEND=local \
  .venv/bin/alembic upgrade head
DATABASE_URL=sqlite:///./dev.db QUEUE_MODE=inline STORAGE_BACKEND=local PYTHONPATH=.:.. \
  .venv/bin/uvicorn app.main:create_app --factory --reload
```

## Tests and lint

```bash
PYTHONPATH=.:.. pytest -q          # 33 tests, no Docker, no network
ruff check . && ruff format --check .
```

## Quick tour

```bash
curl -X POST localhost:8000/v1/auth/register -H 'content-type: application/json' \
  -d '{"email":"me@example.com","password":"a-long-password"}'      # returns access + refresh tokens
# create an API key (shown once) with POST /v1/api-keys, then:
curl localhost:8000/v1/lifelogs?date=2026-12-01 -H "X-API-Key: rm_..."
```

Main endpoints: `POST /v1/auth/{register,login,refresh}`, `GET/POST/DELETE /v1/api-keys`,
`POST /v1/ingest/check`, `POST /v1/ingest/recordings`, `GET /v1/lifelogs`,
`GET/DELETE /v1/lifelogs/{id}` (cloud copy only), `GET /v1/lifelogs/{id}/audio`,
`GET /v1/download-audio`, `GET/POST /v1/export`, `GET /v1/export/{id}`.
Rate limit: 180 requests/min per key or user, then `429` with `retryAfter`.

Import existing Mac recordings: `python -m app.cli seed --dir ../data/recordings`.

Conventions are in `CLAUDE.md`.
