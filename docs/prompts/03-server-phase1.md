# Prompt 03: Cloud server, phase 1

Run in plan mode first. Needs Docker Desktop running.

```
Read CLAUDE.md (Section 4 and Section 12), docs/MULTIPLATFORM_PLAN.md, server/CLAUDE.md, and pendant/opus_decoder.py, pendant/transcribe.py, pendant/transcript_export.py, pendant/audio_store.py first.

Build Phase 1 in server/. Do not break the existing pendant/ package or its tests. Do not add any code that talks to the Pendant.

Stack: Python 3.12, FastAPI, SQLAlchemy 2 with Alembic, PostgreSQL, Redis with RQ for the worker, S3 compatible storage (MinIO locally, any S3 endpoint in production via env vars), ffmpeg and libopus, faster-whisper. Package layout: server/app/{api,core,db,models,schemas,services,workers}, server/tests, server/alembic.

Reuse, do not rewrite: import or vendor the Opus frame handling, transcription and transcript formatting from pendant/. If importing cross-package is awkward, move shared logic into a small shared package and make pendant/ import it, keeping all existing tests green.

Data model: users, devices (user_id, mac, name, last_seen), recordings (device_id, session, run, first_absolute_timestamp_ms, duration_ms, page_count, opus_key, ogg_key, wav_key, status), pages (device_id, session, run, seq unique), transcript_segments (recording_id, start_ms, end_ms, text), api_keys (hashed, prefix, name, revoked_at), export_jobs.

Endpoints (all under /v1, JSON, OpenAPI documented):
- POST /auth/register, POST /auth/login, POST /auth/refresh (JWT access plus refresh)
- POST /ingest/check: body is a list of page keys, returns which are unknown
- POST /ingest/recordings: multipart with raw opus bytes plus metadata JSON (device mac, session, run, page seqs, first_absolute_timestamp_ms, chunk_offsets). Idempotent by device plus session plus run plus seq. Stores the raw file, enqueues processing, returns recording id.
- GET /lifelogs (query: date, start, end, timezone, search, cursor, limit, direction, includeMarkdown, includeHeadings, includeContents), GET /lifelogs/{id}, DELETE /lifelogs/{id} (cloud copy only)
- GET /download-audio (startMs, endMs, max 2 hour window, Ogg Opus, streams or redirects to a short lived signed URL)
- GET /export (start, end, format md|txt|json|wav) creating an export job, plus GET /export/{id} status and download link
- GET and POST and DELETE /api-keys. Auth via Authorization bearer JWT or X-API-Key header.
- Rate limit 180 requests per minute per key or user, respond 429 with a retryAfter value.
- GET /health

Worker: decode raw opus to Ogg Opus and WAV (16 kHz mono), transcribe with faster-whisper (model size and language from env, default small and en), write segments with timestamps relative to first_absolute_timestamp_ms, mark the recording ready. Failed jobs are retried and visible in a status field.

Security: audio only via short lived signed URLs, private bucket, passwords hashed with argon2 or bcrypt, API keys stored hashed and shown once, CORS limited to env configured origins, per user isolation enforced in every query.

Ops: docker-compose.yml (api, worker, postgres, redis, minio, with healthchecks), .env.example with every variable, Dockerfile, Makefile with make up, make test, make migrate, make seed.

Seed command: python -m app.cli seed --dir ../data/recordings imports existing local recordings through the same ingest path so I can test with real data.

Tests (pytest): ingest idempotency, check endpoint, auth, API key auth and rate limit, per user isolation, the worker pipeline with a short synthetic opus recording (mock the transcription model in tests), export range logic. Run ruff and pytest and report results.

Write server/README.md with exact run steps. Commit in small steps. Do not push. Tell me exactly what to test by hand when done.
```
