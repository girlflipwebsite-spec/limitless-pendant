# server/ instructions

Read the root `CLAUDE.md` first (Section 4 safety rules and Section 12 Rememo AI scope apply here).

## Stack

Python 3.12, FastAPI, SQLAlchemy 2, Alembic, PostgreSQL, Redis + RQ, S3-compatible object storage, faster-whisper, pytest, ruff. Runs with docker compose.

## Folder conventions

- `app/`: FastAPI app. `app/api/` routers (one file per resource, all under `/v1`), `app/models/` SQLAlchemy models, `app/schemas/` Pydantic models, `app/services/` business logic, `app/workers/` RQ jobs, `app/core/` config and security.
- `alembic/`: migrations. Every schema change is a migration, never edit the database by hand.
- `tests/`: pytest, mirrors `app/`.
- Reuse the proven Python modules from `pendant/` (opus decoding, transcript export) instead of rewriting them. Import or copy them unchanged and cover with tests.

## How to run and test

```bash
docker compose up            # API, Postgres, Redis, MinIO, worker
pytest                       # tests
ruff check . && ruff format --check .
alembic upgrade head         # apply migrations
alembic revision --autogenerate -m "message"
```

(Commands become real as the server is built; keep this list accurate.)

## Code style

- Type hints everywhere, ruff clean, small functions, no business logic in routers.
- Settings come from environment variables via one config module. Commit `.env.example` only.
- Ingest is idempotent: dedupe on `device_id + session + run + seq`. The server is the source of truth.
- Mirror the official API shape where the plan says so (`/v1/lifelogs`, `/v1/download-audio`), rate limit 180/min with `429` and `retryAfter`.

## Never do

- Put secrets, keys or credentials in code, tests, logs or prompts.
- Make a storage bucket public. Audio is served only by short-lived signed URLs, with per-user isolation on every query.
- Add or send any new Pendant command. The server never talks to the Pendant at all.
- Add an endpoint that deletes anything on the Pendant. Delete only removes cloud copies.
- Commit real recordings or transcripts (`data/`).
- Use Limitless branding anywhere.
