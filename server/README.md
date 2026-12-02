# server/

Rememo AI cloud backend: ingest API, storage, decoding, transcription, and the
`/v1` API the web and mobile apps talk to.

**Status: not built yet.** See `docs/prompts/03-server-phase1.md` and
`docs/MULTIPLATFORM_PLAN.md` Section 3.

## Planned stack

Python 3.12, FastAPI, PostgreSQL, SQLAlchemy 2 + Alembic, Redis + RQ,
S3-compatible object storage, faster-whisper. Runs with `docker compose`.

## How to run

Not available yet. Once built: `docker compose up` from this folder, tests with `pytest`.

See `server/CLAUDE.md` for conventions.
