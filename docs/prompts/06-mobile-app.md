# Prompt 06: Mobile app (Flutter), only after the spike passes

Use the spike logs to decide: if background BLE was reliable, build on flutter_blue_plus. If not, build a native BLE layer for the failing platform behind PendantTransport and tell me first.

```
Read CLAUDE.md (Section 4 and 12), mobile/CLAUDE.md, mobile_spike/ (the working BLE code and its README), docs/DESIGN_TOKENS.md, and look at docs/wireframes/m1-today.png, m2-detail.png, m3-pendant.png, m4-settings.png.

Create the real app in mobile/ (Flutter, iOS and Android). Name Rememo AI, bundle id com.hustlygrow.rememo. Reuse the spike's PendantTransport, protobuf code and sync logic; move them into mobile/lib/pendant/ and delete mobile_spike/ only after the new app syncs on a real phone.

Architecture: feature folders (auth, today, detail, pendant, settings), Riverpod for state, drift (SQLite) for the local queue and cache, dio for the API with token refresh, secure storage for tokens. The BLE layer stays behind PendantTransport. Keep the spike's ReplayTransport and add a hidden Developer screen (long press the version in Settings) with "Use replay fixture instead of Bluetooth", so every feature below can be built and tested without a Pendant. Real BLE behavior can only be tested by the client, so keep all hardware dependent code small, isolated and heavily logged. Safety: only the four allowed commands, hard coded allowlist with a unit test that fails if another command type is ever built.

Features, in this order:
1. Login and register against the server.
2. Pendant tab: scan and connect, battery, storage, firmware, sync progress, "connected elsewhere" guidance, safety note.
3. Sync engine: connect, set time, download, group pages into recordings the same way pendant/audio_store.py does, ask POST /v1/ingest/check which pages are new, store recordings locally in drift as an upload queue.
4. Upload queue: background uploads with retry and backoff, Wi-Fi only option, status per recording (waiting, uploading, uploaded, failed), survives app restarts.
5. Background: Android foreground service with notification and reconnect; iOS background mode and state restoration as proven in the spike. Make "Keep connected in background" a setting.
6. Today tab: day view per the wireframe, cloud status card, conversation cards, pull to refresh, calendar date picker, search.
7. Conversation detail: audio player with seek, transcript synced to playback, download audio and transcript, share.
8. Settings per wireframe: sync options, language, retention, delete cloud data, sign out.

Design: follow the wireframes and tokens. Touch targets at least 44 px, dark mode later.

Quality: flutter analyze clean, unit tests for protocol, queue and dedupe logic, widget tests for the main screens. Update mobile/README.md with run steps for a real Android phone and a real iPhone. Commit in small steps; do not push. Tell me exactly what to test on each phone, including leaving it in the background overnight.
```
