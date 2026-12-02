# Rememo AI: Multi-Platform Plan (Mac app -> Cloud + iOS + Android + Web)

App name: Rememo AI. Status: DRAFT for client approval. Written 2026-12-02. Read together with CLAUDE.md (safety rules in Section 4 still apply to every platform).

## 1. Goal

Today: Pendant -> Mac (Python, bleak) -> local files -> local transcript.

Target:

```
Pendant --BLE--> Phone app (iOS / Android)  --\
Pendant --BLE--> Mac app (existing, + upload) ---> Cloud API --> Storage + Transcription
                                                       |
                                          Web app (login, browse, read transcript, download audio)
```

1. Phone app stays connected to the Pendant as much as the OS allows.
2. Every new recording is uploaded automatically to our cloud (no manual step).
3. A web app lets the user open any day or date range, read the transcript, play and download the audio, and export.
4. The same flow also works from the existing Mac app (it gets an upload step).

## 2. What the official Limitless product does (taken from Demo_video)

Video 1 (Developer Platform docs, mobile browser):
- API key auth via `X-API-Key` header, created in the Developer settings page
- `GET /v1/lifelogs` (list/search by date, start, end, timezone, search text, isStarred, cursor, limit, direction, includeMarkdown, includeHeadings, includeContents)
- `GET /v1/lifelogs/{id}`, `DELETE /v1/lifelogs/{id}`
- `GET /v1/download-audio` (Ogg Opus for a time range, `startMs`/`endMs`, max 2 hour window, `audioSource` default pendant)
- Chats endpoints (`/v1/chats`, `/v1/chats/{id}`, delete)
- Rate limit 180 requests per minute per key, `429` with `retryAfter`
- MCP server URL so Claude / ChatGPT can query lifelogs

Video 2 (iOS app, 4 tabs):
- Lifelog: day view ("Today" dropdown), conversation cards with AI titles and time, "Listening..." live card, calendar date picker, search, starred entries
- Reminders: lists (Work, Personal, Groceries), AI suggested reminders, manual add
- Ask: chat over your own recordings, model picker, chat history with search, rename, share link/unshare
- Settings: Listening on/off, Pendant status, Pendant usage guide, Notifications, Theme, Customize (name, what you do, verbosity, personality), Limitless Live, Custom prompts, Integrations (Google, Reminders), Transcription language, Custom word dictionary, Saved voices (speaker identification), Keep audio (retention), Shared lifelogs, Account

"Same to same" is split into must-have (Section 6, phases 1 to 5) and later (phase 6: Ask, Reminders, speaker labels).

## 3. Architecture

### 3.1 Phone and Mac apps are thin

They do only three things: talk BLE to the Pendant, keep a local queue, upload. Opus decoding, transcription, search and everything else run in the cloud. Reason: the existing `opus_decoder.py` (custom frame boundary detection) and `transcript_export.py` are already Python and already proven on real hardware, so they move to the server unchanged instead of being rewritten in Dart or Swift.

What the phone must port from Python (protocol only):
- BLE UUIDs (service `632de001`, control `632de002`, data notify `632de003`)
- Protobuf from `proto/pendant.proto` (generate Dart or Swift/Kotlin code with protoc)
- Envelope framing and fragment reassembly (`protocol.py`)
- ONLY the allowed commands: `get_device_info`, `get_device_status`, `set_current_time`, `download_flash_pages` (batch mode)
- IMPORTANT learned on real hardware: control writes MUST be write-with-response (`response=True`). MTU 498. Download idle timeout 30s (device pauses between bursts).

### 3.2 Upload unit

Per recording (same grouping as `audio_store.py`: pages sharing session + run):
- raw opus bytes
- metadata JSON: device MAC/serial, session, run, page seqs, `first_absolute_timestamp_ms`, `chunk_offsets`
- idempotency key: `device_id + session + run + seq range`

The Pendant returns everything currently stored on every download, so BOTH client and server must dedupe. Server is the source of truth: client asks `POST /ingest/check` with page keys, uploads only unknown ones. This also makes Mac + phone + (any future client) safe to run against the same Pendant.

### 3.3 Cloud

- API: FastAPI (Python, reuses existing modules)
- DB: PostgreSQL (users, devices, recordings, transcript segments, api_keys, jobs)
- Object storage: S3 compatible bucket (Cloudflare R2 or Backblaze B2 for low cost). Private bucket, signed URLs only.
- Worker: queue (RQ or Celery with Redis). Steps: store raw -> decode to Ogg Opus + WAV with libopus/ffmpeg -> transcribe (faster-whisper small/medium on CPU to start, swap to a hosted API later if volume needs it) -> write segments with timestamps -> search index (Postgres full text first)
- Hosting: one VPS with docker compose is enough for v1
- Web: Next.js + Tailwind

### 3.4 API (mirror the official shape so existing integrations work)

- `POST /v1/ingest/check`, `POST /v1/ingest/recordings` (app side)
- `GET /v1/lifelogs`, `GET /v1/lifelogs/{id}` (same query params as official)
- `GET /v1/download-audio?startMs=&endMs=` (Ogg Opus, 2 hour cap, same as official)
- `GET /v1/export?start=&end=&format=md|txt|json|wav` (date range export, mirrors what CLI `transcribe` and `combine-audio` do today)
- Auth: `X-API-Key` for integrations, short lived JWT for the apps and web login
- Rate limit 180/min with `429` + `retryAfter`
- No delete endpoint exposed to the Pendant itself. Delete only removes cloud copies.

### 3.5 Web app pages

Login, day view (conversation cards, calendar, search, star), conversation detail (audio player synced to transcript timestamps, download audio, download transcript), date range export, devices (last sync, battery, storage), API keys, settings (language, keep audio retention).

## 4. Mobile specifics (be honest about limits)

- Framework: Flutter (one codebase for iOS + Android; `flutter_blue_plus` for BLE, `protobuf` Dart package). Native Swift/Kotlin is the fallback if background BLE proves flaky.
- Android: foreground service with a persistent notification + Companion Device Manager. This is reliable for "always connected".
- iOS: `bluetooth-central` background mode + CoreBluetooth state restoration + a never-timeout pending connect. This works well but iOS can still suspend or kill the app. Treat "always connected" on iOS as best effort, and design sync to be catch-up based (pull everything stored on next connect). Because the Pendant stores audio on its own flash, nothing is lost when the phone is disconnected.
- Only ONE BLE central can hold the Pendant at a time. Phone app, Mac app and the official Limitless app compete. The apps need a clear "connected elsewhere" message.
- Pairing: no manual pairing needed (same as Mac). iOS may show a one time system prompt.
- Store accounts: Apple Developer ($99/yr) and Google Play ($25 once). Needs a real iPhone and a real Android phone for BLE (simulators have no Bluetooth).
- Do NOT use Limitless name, logo or copied UI assets in the apps or store listings. Different product name. Matching features is fine, copying branding is a store rejection and trademark risk.

## 5. Safety, privacy, legal

- Section 4 of CLAUDE.md applies to mobile code too: read only, no reset, no erase, no rekey, no firmware. Hard code the same allowlist in the phone app.
- This data is private conversations. TLS everywhere, encryption at rest, per user isolation, signed URLs, retention setting, real account deletion.
- Audio recording consent laws vary by country and state. That is the end user's responsibility, but the app should show a short notice at first run.

## 6. Phases

| Phase | What | Needs Pendant? | Rough hours (estimate) |
|---|---|---|---|
| 0 | Client approval of scope, budget, hosting. Update CLAUDE.md non-goals (mobile app, cloud dashboard, user accounts are currently listed as NON-goals) | No | 2 |
| 1 | Cloud backend MVP: ingest, storage, decode, transcribe, list/get/download-audio API, API keys | No (use existing `data/recordings`) | 25-35 |
| 2 | Mac app upload step (`pendant upload` + auto upload after `sync`) | Yes (Mac) | 6-10 |
| 3 | Web app MVP: login, day view, detail, player, downloads, date range export | No | 30-40 |
| 4 | Android app (Flutter): BLE sync, foreground service, upload queue | Yes | 40-60 |
| 5 | iOS app (same Flutter code + iOS background handling), TestFlight | Yes | 25-40 |
| 6 | Later: Ask AI over transcripts, reminders, speaker labels, push notifications, MCP endpoint | No | quote separately |

Total phases 0 to 5: roughly 130 to 195 hours. These are planning estimates, not a quote.

Why Mac upload comes before mobile: the Mac BLE path is already proven on the real Pendant, so Phases 1 to 3 give a full working end-to-end (Pendant -> cloud -> web) before any mobile BLE risk is taken.

## 7. Risks

1. iOS background BLE reliability (mitigated by catch-up sync design).
2. Transcription cost and speed at scale (CPU faster-whisper is slow for long audio; plan a hosted API option).
3. Pendant connection contention between phone, Mac and official app.
4. Budget: original agreement was $5/hour, 30 hour cap ($150). This scope is several times larger and needs a new agreement before work starts.
5. Firmware `device_info` mapping is only partly decoded (cosmetic, does not block sync).
