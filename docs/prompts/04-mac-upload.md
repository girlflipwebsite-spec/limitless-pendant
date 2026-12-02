# Prompt 04: Mac app upload step

Run after the server (prompt 03) works locally. Test with the real Pendant on the Mac.

```
Read CLAUDE.md (Section 4 and 12), server/README.md and the ingest endpoints in server/app/api, then pendant/cli.py, pendant/audio_store.py, pendant/sync_state.py and pendant/config.py.

Add cloud upload to the existing Mac tool without changing how sync talks to the Pendant. No new Pendant commands.

1. New module pendant/uploader.py: for each locally saved recording not yet uploaded, call POST /v1/ingest/check with its page keys, then POST /v1/ingest/recordings with the raw opus and metadata JSON. Retry with backoff on network errors. Track uploaded state in data/upload_state.json so reruns are cheap.
2. Config: REMEMO_API_URL and REMEMO_API_KEY from environment or data/rememo_config.json (never committed). New CLI commands: pendant login (store the API key), pendant upload, pendant upload --status.
3. Make pendant sync optionally upload right after a successful download when config exists (flag --no-upload to skip). A failed upload must never fail or undo the local sync.
4. Add an Upload status line and a "Cloud upload" checkbox to the local web GUI (pendant/webapp.py) that reuses the same code.
5. Tests with a mocked HTTP server for: already-known pages are skipped, retry on failure, state file updates, upload failure does not break sync. Keep all existing tests passing.
6. Update README.md with the new commands and a short troubleshooting section.

Commit in small steps and give me the exact commands to test on the real Pendant: scan, sync, then confirm the recordings and transcripts appear in the server.
```
