# Limitless Pendant Independence Project

**Goal:** Build a small macOS utility that connects directly to a Limitless Pendant over Bluetooth, downloads recordings, saves them locally, transcribes them, and produces a clean daily transcript, without depending on the Limitless cloud service (which is discontinuing Pendant support).

Target pipeline:

```
Limitless Pendant -> Mac (local BLE app) -> local audio files -> local transcript -> ChatGPT (manual upload)
```

Not this anymore:

```
Limitless Pendant -> Limitless servers -> export -> ChatGPT
```

---

## 1. Project Summary

The client owns a Limitless Pendant (no longer manufactured). Limitless is ending Pendant support. The client wants to keep using the physical hardware by talking to it directly over Bluetooth instead of through Limitless's app/cloud.

This is not a from-scratch reverse engineering project. Other developers have already reverse engineered the Pendant's BLE protocol. The job here is to adapt and build on that existing work, not to redo it.

## 2. What the Finished Tool Should Do

1. Open the app, Pendant shows as connected
2. Click "Sync Pendant"
3. Downloads all NEW recordings not already downloaded
4. Saves original audio locally, organized by date
5. Preserves accurate recording timestamps
6. Transcribes the recordings
7. Produces one clean daily transcript/export file (TXT, Markdown, or JSON) ready to paste/upload into ChatGPT

## 3. Explicit Non-Goals (do not build these)

These non-goals describe the original Mac tool. They are superseded for Rememo AI by Section 12.

- AI summaries inside the app
- A chatbot
- A cloud dashboard
- User accounts
- A social network
- A mobile app
- Fancy graphics/UI polish
- Anything resembling Omi

ChatGPT handles the intelligence layer after the transcript exists. This app's only job is: connect, download, organize, transcribe, export.

## 4. Hard Safety Rules (non-negotiable without explicit client discussion first)

The Pendant is discontinued hardware and effectively irreplaceable. Until told otherwise:

- Read-only wherever possible
- Do NOT factory reset the device
- Do NOT erase recordings from the device
- Do NOT flash or modify firmware
- Do NOT change the device's encryption key ("rekey") without stopping and discussing it with the client first
- Do NOT make destructive Bluetooth pairing changes
- Do NOT do anything that could stop the Pendant from continuing to work with the official Limitless app
- The client will keep using the official Limitless app during development, testing must not interfere with that

If any step in the plan below requires breaking one of these rules, stop and flag it instead of proceeding.

**How the code enforces this today:** `pendant/protocol.py` has an explicit
`ALLOWED_COMMANDS` allowlist (info/status/clock-sync/download only) and
`create_command()` refuses anything outside it with a `ValueError`. The CLI
(`pendant/cli.py`) never calls factory-reset, storage-clear, rekey, or
firmware-update commands. `proto/pendant.proto` still defines those message
types (needed to correctly parse/ignore them if the device ever sends
related fields), but nothing in this codebase constructs or sends them.

## 5. Team & Workflow Reality

- **Developer:** works on a Windows PC, uses Claude Code, does not own a Mac and does not have physical access to the Pendant.
- **Client:** owns the Mac and the physical Pendant, is the hardware tester. Will run builds, send screenshots/logs/screen recordings/error messages, and is available for a screen-share call when needed.
- **Implication:** Anything that needs actual Bluetooth communication with the actual Pendant can only be verified on the client's machine. Development should be structured to minimize how often that loop is needed (see Section 8).

### Practical setup

- Use **Python**, not Swift/native macOS, for the core engine (BLE, protocol, audio, transcript logic). Python is not compiled, so the exact same source the developer writes on Windows runs unchanged on the client's Mac. No Xcode, no Mac build machine needed for this part.
- Use a **private GitHub repo** as the handoff mechanism. Developer pushes changes; client runs `git pull` and re-runs the script. Cleaner than sending zip files back and forth.
- Client needs Python 3.11+ installed on the Mac (`python3 --version` to check, install via python.org or Homebrew if missing), then `pip install -r requirements.txt`, then run the script.
- For Phase 5's "one button" feel: a simple `.command` file (double-clickable on macOS, just runs a shell command) is enough. Building a full native `.app` bundle is not necessary and is not something the developer can produce without a Mac anyway.

## 6. Budget & Timeline

- Rate: $5/hour
- Hard cap: 30 hours / $150 total, do not exceed without asking first
- **Checkpoint at hour 16:** by this point, either (a) at least one real recording has been successfully downloaded and turned into a playable audio file, or (b) there is a very clear, specific understanding of exactly what is blocking that. If neither, stop and reassess before continuing.
- Note: this rate is low for the specialized skill mix this project actually needs (BLE protocol work, encryption, cross-platform Bluetooth debugging). Worth keeping in mind if scope creeps.

## 7. Research Findings (already done, don't redo this)

### 7.1 Reference implementation

**https://github.com/sdelcore/pendant-cli**

Python CLI tool that already reverse-engineered the Pendant's BLE protocol from the Limitless Android app (v2.1.6). Treated as the primary reference for this project (cloned locally under `.reference/pendant-cli`, gitignored - not part of this repo's own history). This project's code is a fresh, macOS/bleak-only implementation informed by that research, not a copy of their Linux/D-Bus-based code.

Full protocol is documented in that repo's `PROTOCOL.md` (BLE characteristic UUIDs, protobuf message definitions, message fragmentation format).

### 7.2 Platform gap

`pendant-cli` targets **Linux** (uses `bluetoothctl`/BlueZ via `dbus-python` and `PyGObject` for pairing). Its BLE library, `bleak`, is cross-platform and does support macOS (via CoreBluetooth). This project uses bleak directly with no Linux-specific dependencies.

**Resolved (2026-09-27):** confirmed on real hardware. `scan()` + `connect()` alone are sufficient - no pairing/bonding step of any kind, manual or automatic, is needed. The client also confirmed the Pendant never appears in System Settings > Bluetooth at all (it's BLE-only, not a classic audio/HID device), so manual pairing was never available as an option anyway. The actual blocker that looked like a bonding/pairing issue (commands sent successfully but no response ever came back) turned out to be unrelated: the Control characteristic needed a real GATT Write Request (`response=True`) rather than write-without-response, which the device's application layer was silently never receiving. See `pendant/ble_client.py::_send()`.

### 7.3 Excluded alternative: firmware-based approach

**https://github.com/shade-familiar/limitless-libre** exists (open-source firmware for the Pendant's nRF5340 chip). Not used here, it requires flashing new firmware, which violates the safety rules in Section 4. Mentioned here only so it's not "rediscovered" and accidentally pursued later.

### 7.4 The single biggest open question: audio encryption

Per the protocol docs, the Pendant supports **optional** audio encryption (X25519 key exchange + ChaCha20-Poly1305). The audio payload can arrive in one of two protobuf fields:

- `codec_beamforming_data` - plain Opus, directly decodable, no issue
- `encrypted_codec_beamforming_data` - locked, needs a private key to decrypt

If this specific Pendant has encryption turned on (tied to Limitless's own server key):

- Downloaded recordings will be unreadable ciphertext, not playable audio
- The only way to decrypt is to inject a new key pair onto the device (a "rekey"), which Section 4 says not to do without discussion
- Rekeying makes ALL existing recordings on the device permanently undecryptable (Limitless's private key is never available to us), only recordings made after the rekey would be readable
- It's unconfirmed whether rekeying would break the official Limitless app's ability to sync future recordings, this needs to be treated as a real risk, not assumed away

**This is exactly what the hour-16 checkpoint is for.** Phase 1 should determine which of the two fields is actually populated on this Pendant before any further time is spent. If encrypted, that's a decision point for the client (Section 9), not a coding problem to solve unilaterally.

**Current implementation status:** `pendant/protocol.py`'s `extract_audio_from_flash_page()` detects and reports which field is populated per chunk, and `pendant sync` prints an explicit warning + summary if any recording comes back encrypted. No decryption or key-injection code exists in this repo at all - that's deliberately left unimplemented pending a client decision.

**RESOLVED 2026-09-27 - this Pendant is NOT encrypted.** `sync` downloaded 20 real recordings from the client's device (308 pages total, 75 new) and not one triggered the encryption warning - meaning every recording used the plain `codec_beamforming_data` field. This is the single biggest question the whole project plan was waiting on, and it resolved in the good direction: **no rekey decision is needed at all**, and none of the client's existing recordings are at risk. Section 9's rekey decision point is moot for this device. Next: decode one of the saved `.opus` files to confirm it's a real, playable recording with a sensible timestamp (the last unverified piece of Phase 2).

## 8. Phased Build Plan

Work that can be built and tested on Windows without the client (no hardware needed):

- Protobuf message construction/parsing (using the `.proto` definitions from `pendant-cli`)
- Opus-to-WAV decoding logic (test against sample/dummy Opus files)
- Timestamp math and date-based folder organization
- Transcript formatting/export (TXT/Markdown/JSON)
- Sync-state tracking (remembering what's already downloaded)

Work that can only be tested on the client's Mac with the real Pendant:

- BLE scan/pair/connect on macOS
- Reading device info/status
- Downloading real flash pages
- Checking which audio field is populated (the encryption question, Section 7.4)
- Anything involving actual timing/reliability of the real device

### Phase 1: Detection & Diagnostics

- Clone and study `pendant-cli`
- Port scan/connect logic toward macOS (via `bleak`)
- Get device info/status reading working (battery, firmware, storage, recording state)
- Generate detailed logs for the client to send back
- Read-only only

### Phase 2: Critical Milestone, One Recording

- Client makes a short test recording
- Download it, determine encrypted vs plain audio field
- If plain: decode to a playable WAV file, confirm approximate timestamp
- If encrypted: STOP, report findings, bring the rekey tradeoff to the client for a decision (do not decide unilaterally)

### Phase 3: Reliable Sync

- Track already-downloaded recordings (avoid re-downloading)
- Save originals locally, organized into date folders

### Phase 4: Transcription

- Add transcription (local Whisper/whisper.cpp or an API, developer's call based on cost/quality)
- One clean daily transcript with timestamps

### Phase 5: Simple Interface

- One-button "Sync Pendant" experience
- A `.command` launcher or minimal GUI is enough, no need for a compiled native app

## 9. Decision Points Reserved for the Client

Do not resolve these unilaterally in code, surface them and wait for an answer:

- Whether to rekey the device if recordings turn out to be encrypted (Section 7.4), including accepting that old recordings become permanently unreadable and that the official app's future behavior is uncertain
- Any pairing change that risks disrupting current use of the official Limitless app
- Any step that isn't strictly read-only

## 10. Working Agreement for Claude Code

- Read this entire file before writing code.
- Treat Section 4 (Hard Safety Rules) as absolute. If a task seems to require violating one, stop and explain the tradeoff instead of proceeding.
- Build and test everything in Section 8's "no hardware needed" list independently first.
- For anything needing the real Pendant, prepare clear step-by-step instructions and specific log output to request from the client, then wait for their reply before continuing.
- Track rough hours spent per session against the 30-hour cap and flag it if getting close.
- Report the Section 7.4 encryption finding clearly and explicitly as soon as it's known, this changes the rest of the project's scope.

## 11. Current Status (update this as work progresses)

**Phase 1 code complete, not yet hardware-tested.** Built and unit-tested on Windows (no Pendant available here):

- `proto/pendant.proto` + generated `proto/pendant_pb2.py` - full wire protocol
- `pendant/protocol.py` - BLE envelope framing, restricted command builder (see Section 4 above), response parsing, flash-page audio extraction with encryption detection
- `pendant/ble_client.py` - bleak-based scan/connect/status/info/sync client for macOS
- `pendant/opus_decoder.py` - raw Opus frame boundary detection + decode to WAV
- `pendant/audio_store.py` - groups downloaded pages into recordings, saves them into `data/recordings/<YYYY-MM-DD>/`
- `pendant/sync_state.py` - tracks already-downloaded pages so re-running sync doesn't re-save them
- `pendant/transcribe.py` + `pendant/transcript_export.py` - local Whisper transcription (Phase 4), daily Markdown/TXT/JSON export
- `pendant/cli.py` - `scan`, `status`, `info`, `sync`, `decode`, `transcribe` commands, each writing a session log to `data/logs/`
- `Sync Pendant.command` - Phase 5 one-button launcher
- `tests/` - protocol, sync-state, and audio-store unit tests all pass on Windows with no hardware; an Opus round-trip test is included but skips unless real libopus is installed (it will run on the client's Mac)

**Resolved:** a direct BLE connection from a Mac (scan + connect, no pairing of any kind) is sufficient for the device to respond to commands - confirmed on the client's real hardware (see the 2026-09-27 entries below). **Still not known:** whether this Pendant's recordings are encrypted (Section 7.4) - that's the next thing Phase 2 needs to check once `sync` is confirmed working.

**2026-09-18 update:** client relayed Limitless's own support content confirming the Pendant is BLE-only and isn't manually paired via System Settings like a normal Bluetooth device (see Section 7.2). Removed the incorrect "pair via System Settings first" instruction from README.md and the corresponding assumption from `pendant/ble_client.py`'s docstring - the tool now relies on `scan` + `connect` alone, with any bonding expected to happen automatically (possibly via a one-time macOS pairing popup). Still unverified on real hardware.

**2026-09-27 update - first real hardware test:** client ran `python -m pendant.cli status` on their actual Mac and Pendant. Good news: `scan` + `connect` succeeded on the first real attempt - no manual System Settings pairing was needed, no exception, `start_notify` enabled fine. That resolves the Section 7.2 question in the "no pairing needed" direction.

New finding: after connecting, `get_device_status` was sent (write succeeded, no GATT error) but no `device_status` response ever came back within the 15s timeout, raising `asyncio.TimeoutError` in `pendant/ble_client.py::_request`. Per PROTOCOL.md's explicit warning ("The Pendant will NOT respond to any commands until it is properly bonded"), the leading theory is that the GATT-level connection succeeded but the device's firmware is still waiting on a lower-level bond/encryption handshake that a plain `connect()` doesn't trigger on macOS - CoreBluetooth only prompts for pairing when a characteristic explicitly requires it, and apparently this one doesn't in a way that's forcing that here. Not yet confirmed; could also be a missing handshake step (e.g. needing `SetCurrentTime` first) rather than bonding specifically.

Added in response, all pushed:
- `pendant/ble_client.py`: logs every sent command and every received notification (type + byte length), including partial fragments - previously silent, so the next log will show definitively whether the device replies with *anything* at all
- `pendant/cli.py`: `status`/`info`/`sync` now attempt a best-effort clock sync first (matching the documented flow) and, on a timeout, print concrete next steps (try pairing via System Settings as a fallback despite the above, tap the device awake, make sure it's not connected to the phone app) instead of a raw Python traceback

**2026-09-27 follow-up - confirmed with the debug logging:** client re-ran `status` with the updated code. MTU negotiated at 498, matching pendant-cli's documented `PREFERRED_MTU` ("matches Limitless app") - a good sign the BLE link itself behaves identically to the official app. Both `set_current_time` (18 bytes) and `get_device_status` (14 bytes) were sent successfully (no write error), but the new per-notification logging shows **zero** `[debug] received response...` or `[debug] received BLE fragment...` lines for either one - meaning literally nothing came back over the notify characteristic at all, for two different commands in a row. This is strong (not yet 100% certain) evidence for the bonding theory over a framing/encoding bug: our own protocol round-trip tests already pass, and PROTOCOL.md documents exactly this silent-ignore-until-bonded behavior.

Next step (on the client): try pairing the Pendant once via System Settings > Bluetooth (even though Section 7.2 says it may not show up there) and report exactly what happens - does it appear in the device list at all, under what name/section, and what happens on clicking Connect/Pair - then re-run `status`. This is now the most likely unblock; if the device doesn't even appear in System Settings, that's equally important information and means we need a different way to force bonding (there is no portable "pair now" call in bleak on macOS, unlike Android's `createBond()` that pendant-cli relies on for Linux).

**2026-09-27 follow-up 2 - System Settings dead end confirmed:** client checked - the Pendant does not appear in System Settings > Bluetooth at all, confirming it can't be manually paired that way (bleak's `pair()` is also a no-op/unimplemented on the macOS/CoreBluetooth backend, so there's no code-level "pair now" call either). Added `pendant explore` (`pendant/cli.py` + `PendantClient.explore_services()` in `pendant/ble_client.py`): a fully read-only command with no protocol commands sent at all, that lists every GATT service/characteristic the device actually exposes and attempts to read any standard (Bluetooth SIG) ones present, particularly the standard Battery Level characteristic (`0x2A19`) - PROTOCOL.md notes battery is read "reliably" from the standard Battery Service, and reading a characteristic that requires encryption is one of the few ways CoreBluetooth can be made to negotiate bonding automatically without an explicit pair API. Waiting on the client to run `explore` and send back its log - that tells us what's really on the device instead of guessing further from documentation alone.

**2026-09-27 follow-up 3 - explore results, and a real lead:** client ran `explore`. Findings:

- The device exposes a standard Battery Service (`0x180F`) with a readable Battery Level characteristic (`0x2A19`) - reading it **succeeded** with no pairing prompt and no error, returning `0x62` = 98%. This proves the BLE link and GATT layer are completely healthy; it also means reading a standard characteristic did *not* trigger bonding (it apparently doesn't require encryption either), so that specific idea didn't pan out.
- The custom service/characteristic layout matches PROTOCOL.md exactly: `632de001` (audio service) with `632de002` `[write, write-without-response]` (Control) and `632de003` `[notify]` (Data); plus the alternate data channel `8d53dc1d`/`da2e7828` `[notify, write-without-response]`.
- Manually re-verified our wire encoding byte-for-byte against the earlier log's exact sizes (18 bytes for `set_current_time`, 14 bytes for `get_device_status`) - both match a correct encoding exactly, field by field. This rules out a framing/encoding bug with very high confidence.

Combined, this narrows the problem precisely: the BLE connection, GATT discovery, and our message encoding are all confirmed correct; only the custom application-layer commands (via the `632de002`/`632de003` characteristics) get silently ignored. This is consistent with PROTOCOL.md's documented bonding gate applying specifically to the custom command processing, not to standard GATT services (which are likely handled by the BLE stack itself, independent of the Pendant's application firmware).

**Live lead, flagged rather than acted on:** `proto/pendant.proto` defines `SetBLEPair { bool enable = 1; }` (field 5 in `ServerCommandMsg`) - a command PROTOCOL.md documents in the schema but does NOT list among its "Verified Working Commands," and pendant-cli never needed it since Linux bonding was handled externally via `bluetoothctl`. This could plausibly be the exact handshake the Android app sends to get the Pendant to accept bonding/commands over BLE. **Not implemented or sent** - per Section 9 ("Any pairing change that risks disrupting current use of the official Limitless app" is a client decision point, not something to resolve unilaterally), this needs the client's go-ahead first, since we don't have confirmed semantics for this field beyond its name. Presented to the client as a question rather than shipped as code.

**2026-09-27 follow-up 4 - restart didn't help, testing write-with-response:** client restarted the Pendant and re-ran `info` - identical timeout, same as `status`. Rules out "stale connection state" and confirms this isn't command-specific (both `get_device_status` and `get_device_info` fail the same way).

Before touching anything pairing-related, tried one more pairing-neutral experiment: `explore` showed the Control characteristic (`632de002`) supports both `write` and `write-without-response`. Changed `PendantClient._send()` in `pendant/ble_client.py` to use `response=True` (a real GATT Write Request, which requires the peripheral's GATT server to acknowledge receipt) instead of `write-without-response` (fire-and-forget, no delivery confirmation). If this now raises an error, that's new information about delivery itself; if it succeeds but we still get no notification, it further confirms the gap is in command *processing* on the device, not delivery. Waiting on the client to re-run `info` with this change.

The developer separately raised trying `SetBLEPair` (a command in the protocol schema that may be the missing handshake) - **explicitly deferred pending the client's own go-ahead**, since it touches Bluetooth pairing behavior per Section 9, and the client hasn't been asked directly yet (this write-response experiment was tried first as a safer, pairing-neutral option).

**2026-09-27 follow-up 5 - PHASE 1 UNBLOCKED, `SetBLEPair` no longer needed:** the write-with-response change worked immediately. `info` now gets real responses back: `device_status`, `battery_status`, `set_current_time_response`, and `device_info` (200 bytes) all arrived. Bonding/pairing was never the actual problem - see the corrected Section 7.2 above. `SetBLEPair` does not need to be raised with the client at all; withdrawing that question.

One new, smaller bug found: the printed `info` output was wrong - `Device name`, `Firmware`, and `Hardware` all came back empty, while `Serial` showed `"1.1.20 b312ca1efaaa"`, which looks like a firmware-version-plus-build-hash string, not a serial number. This means `DeviceInfoMsg`'s field numbers in `proto/pendant.proto` (inherited as-is from pendant-cli's PROTOCOL.md) likely don't match this device's real firmware. Added raw hex-dump logging for every non-bulk response type in `pendant/ble_client.py::_notification_handler` (skips `storage_buffer` to avoid flooding the log during real downloads) specifically so the actual `device_info` bytes can be hand-decoded against the wire format and the schema corrected. Waiting on the client to re-run `info` once more so we get that raw hex.

Phase 1's core question (does a direct BLE connection from a Mac work at all) is now answered: **yes**.

**2026-09-27 follow-up 6 - device_info field mapping fixed:** hand-decoded the raw hex from the client's log (protobuf tag/wiretype walk) and confirmed pendant-cli's documented `DeviceInfoMsg` schema doesn't match this Pendant's real firmware (1.1.20) at all - most of PROTOCOL.md's assumed fields for this message either don't appear on the wire or appear with a different wire type than declared (e.g. the old field 4 `mac_address` shows up as a small varint, not bytes). Confirmed by direct decode: field 3 is a string containing `"1.1.20 b312ca1efaaa"` (firmware version + build hash) and field 9 is 6 raw bytes shaped like a MAC address. Updated `proto/pendant.proto`'s `DeviceInfoMsg` to only declare these two confirmed/best-guess fields (regenerated `pendant_pb2.py`), updated `pendant/protocol.py::parse_response` and `pendant/cli.py`'s `info` command to match, and verified against the actual captured payload - `info` now correctly prints the real firmware version and MAC. The rest of this message's real content (several more fields exist on the wire, including what looks like a nested status-shaped submessage and a 65-byte blob resembling an uncompressed EC public key) is left undeciphered since it doesn't block the mission-critical path.

**2026-09-27 follow-up 7 - HOUR-16 CHECKPOINT MET: `sync` works, no encryption:** ran `sync` for real on the client's Mac. 308 pages received, 75 new, 20 recordings saved as `.opus` files under `data/recordings/2026-09-27/`. **Zero encryption warnings** - every recording used plaintext `codec_beamforming_data`. This resolves Section 7.4 in the good direction: no rekey decision needed, no risk to existing recordings. Combined with the earlier `status`/`info` fix, this satisfies condition (a) of the Section 6 hour-16 checkpoint ("at least one real recording has been successfully downloaded") - just need to confirm one decodes and plays correctly to fully close it out.

Next: `python -m pendant.cli decode` one of the saved `.opus` files, confirm it plays in QuickTime with roughly the right timestamp. Then Phase 3 (already built, just needs this same real-hardware confirmation) and Phase 4 (transcription, already built and demoed with synthetic speech, needs a real recording run through it) are both essentially ready to verify.

**2026-09-28 - PHASE 2 COMPLETE:** decoded `105439_s123r1.opus` (identified as the client's ~10:56am phone call - by far the largest recording in the batch at 302 pages vs. everything else under 65, spanning 10:54:39-11:02:18) to WAV and the client confirmed she can hear it clearly. This closes out every part of the Section 6 hour-16 checkpoint: a real recording downloaded, decoded, and confirmed playable, with no encryption blocking it. Phase 1 and Phase 2 are both done. Remaining work is verifying Phase 3 (sync-state/organization - already exercised for real via the `sync` runs above, effectively confirmed) and Phase 4 (transcription - built and demoed on synthetic speech, next step is running it on this same real recording) and then Phase 5 (the `.command` launcher - already built, not yet tried on real hardware).

**2026-09-28 follow-up - date-range transcripts:** client compared this to the official Limitless app, which lets you pull a combined block of audio (an hour, a week, a month) rather than lots of small clips. The Pendant's own storage doesn't support that at the download level (`DownloadFlashPages` always returns everything currently stored, no date filtering possible - see PROTOCOL.md), so this had to be solved at the local organize/export step instead. Decided with the developer: build combined **transcripts** across a date range (matches the project's actual ChatGPT-upload goal), not combined raw audio files (not useful for that goal, and would need a new audio-merging dependency for no real benefit). Added `--to` to `pendant/cli.py`'s `transcribe` command (`pendant/transcript_export.py`: `transcribe_range()` + `export_transcript_range()`) - e.g. `transcribe 2026-09-01 --to 2026-09-30` writes one combined file with a heading per day, silently skipping days with no recordings. Covered by new tests in `tests/test_transcript_export.py`.

**2026-09-28 follow-up 2 - combined audio added too:** client came back saying transcripts alone aren't enough - she sometimes wants to actually listen back to the voice, not just read text. Added a second, parallel feature: `pendant/audio_export.py`'s `combine_audio_range()` + the `combine-audio` CLI command, mirroring `transcribe`'s single-day/`--to`-range interface but producing one playable `.wav` instead of text (saved to the new `data/audio_exports/` folder). It does not attempt to reconstruct real elapsed time between recordings (gaps can be hours) - clips are joined back-to-back with a short fixed 1-second silence between them, so the result stays compact and continuously listenable. Covered by `tests/test_audio_export.py` (verifies concatenation + gap math and the same day-skipping behavior as the transcript range, with no hardware needed).

**2026-09-29 - final review pass + real recordings verified:** did a full self-review of the codebase before final acceptance testing: `pyflakes` cleanup (a few unused imports, one malformed f-string), made `Sync Pendant.command` resilient to a failed `sync` (it used `set -e`, so a failure previously killed the window silently with no "press any key" pause - looked like a crash), added `.gitattributes` to force LF line endings on `.command`/`.sh` files regardless of any future contributor's git config (a CRLF shebang breaks the launcher on macOS), and fixed stale example output in README.md left over from the `device_info` field-mapping fix. Client then verified real recordings on both new features: `transcribe 2026-09-30` and `combine-audio 2026-09-30` both produced correct output (a 4-line transcript matching a short real recording, and a structurally valid 16kHz mono WAV whose byte count matches its duration exactly).

**2026-09-30 - fixed PENDANT_ADDRESS persistence (real bug found in one-button testing):** testing `Sync Pendant.command` surfaced a real bug: the account's default login shell is bash (confirmed by macOS's own "default interactive shell is now zsh" nag), but the address had only been saved to `~/.zshrc` per the original instructions - so double-clicking the launcher (which opens a shell that doesn't source `.zshrc`) couldn't see `PENDANT_ADDRESS` at all, even though manual Terminal commands worked fine all session (whichever shell those windows happened to use did source it).

Root cause was relying on shell config files for state that should just be the app's own concern. Fixed properly rather than patching around it: `pendant/config.py` now has `save_pendant_address()`/`get_pendant_address()` backed by a plain file at `data/pendant_address.txt` (env var `PENDANT_ADDRESS` still overrides it, for anyone who wants that). `scan` (`pendant/cli.py`) now saves the found address there automatically - no more "copy this export line" instructions at all. `_connected_client()` catches a missing address and raises a clean `click.ClickException` instead of a raw traceback. `Sync Pendant.command` no longer needs its own address pre-check. Updated README.md Section 3.1 and the command reference to match. New coverage in `tests/test_config.py` (env var override, save/read round-trip, missing-address error) - all passing, no hardware needed.

**2026-09-30 follow-up - `Sync Pendant.command` confirmed working:** re-ran `scan` (to save the address via the new file-based mechanism) then double-clicked the launcher on the real Mac - works correctly now, no more shell-dependency issue.

## PROJECT STATUS: all core goals from Section 2 confirmed working end-to-end on the client's real hardware

- Connect: `scan` + `status`/`info` - confirmed
- Download: `sync` - confirmed, not encrypted, sync-state avoids re-downloading
- Organize: date folders - confirmed
- Transcribe: `transcribe` (single day and date range) - confirmed on a real recording
- Export: Markdown/TXT/JSON, plus a combined-audio option beyond the original spec - confirmed
- One-button: `Sync Pendant.command` - confirmed
- Safety: read-only allowlist verified, no destructive command reachable from any code path

Remaining items are optional polish, not blockers: `device_info`'s fuller field mapping is still only partially decoded (Section 7.2 area - cosmetic, doesn't affect sync/transcribe/export), and ongoing day-to-day use will surface anything else.

**2026-09-30 follow-up - optional web GUI added (scope note):** the developer asked whether a friendlier interface was possible - picking dates and exporting without typing CLI commands. This goes beyond Section 3's "Explicit Non-Goals: Fancy graphics/UI polish" and Section 5's "a `.command` file is enough, no native app needed," so it was flagged and confirmed as a deliberate scope addition before building, not assumed. Built as a local-only web page (Flask, bound to `127.0.0.1` only - never network-reachable, so it doesn't become the "cloud dashboard" Section 3 rules out) rather than a native macOS app, keeping the "no Xcode/Mac build machine needed" constraint from Section 5 intact:

- `pendant/webapp.py` - the page (sync button, date-range pickers for transcript/audio export, download links) and Flask routes
- `pendant/jobs.py` - tiny in-memory background job runner so sync/transcribe (which can take minutes) don't hang the browser request; the page polls for progress
- `pendant/cli.py`: new `gui` command opens the page in the default browser
- `Pendant App.command` - launcher, parallel to `Sync Pendant.command`
- Calls the exact same underlying functions the CLI already uses (`PendantClient.sync_recordings()`, `transcript_export`, `audio_export`) - no new way to talk to the Pendant, so the existing `ALLOWED_COMMANDS` safety allowlist still covers everything the GUI can trigger
- Fixed a latent bug found while building this: `transcript_export.py`/`audio_export.py`'s functions had their data-directory defaults bound to `config.RECORDINGS_DIR` etc. *at import time* (a classic Python mutable-default-argument gotcha), so overriding `config.RECORDINGS_DIR` afterward - which the GUI's tests needed to do - was silently ignored. Changed those defaults to `None`, resolved against the live `config` module inside each function body instead. Not currently a bug for the CLI (env vars are read before anything imports), but this was a real correctness gap.
- `tests/test_webapp.py` + `tests/test_config.py` additions: full route coverage (index page, export+download round-trip for both transcript and audio, unknown job, download-before-done, sync route failing cleanly with no saved address) using Flask's test client and the same recording-fixture pattern as the other export tests. Also smoke-tested against a real running server (not just the test client) to confirm actual HTTP/threading behavior. All passing, no hardware needed.

**2026-10-02 - GUI tested on real hardware, two unrelated environment issues found and fixed:**

1. `.venv` had packages split across two different Python versions (`python3.12` and `python3.14` site-packages inside the same venv, apparently from a Python upgrade happening between when the venv was created and when `pip install flask` was run) - `flask` ended up in the 3.14 tree while everything else was in 3.12, so `ModuleNotFoundError: No module named 'flask'` only showed up via the `gui` command specifically. Fixed by deleting and recreating `.venv` from scratch. No code change needed; purely an environment issue, but worth noting here in case it recurs.

2. `combine-audio` failed in the GUI with opuslib's raw `"Could not find Opus library. Make sure it is installed."` even though `brew install opus` reported it already installed and up to date (1.6.1). Root cause: Apple Silicon Homebrew installs under `/opt/homebrew`, which isn't always on the path opuslib's ctypes lookup searches, so "installed via brew" and "opuslib can find it" are two different things. Fixed in `pendant/opus_decoder.py`: a new `_ensure_libopus_discoverable()` runs at import time (macOS only, no-op elsewhere) and points `DYLD_LIBRARY_PATH`/`DYLD_FALLBACK_LIBRARY_PATH` at `$(brew --prefix opus)/lib` (falling back to the standard Apple Silicon/Intel Homebrew paths if `brew` itself isn't on PATH) before opuslib ever gets imported - no manual environment setup needed going forward. Also broadened the exception handling around `import opuslib` from `except ImportError` to `except Exception`, since opuslib raises a plain `Exception` for this specific failure mode, which was silently bypassing our friendlier wrapped error message entirely.

Also hit (separately, Bluetooth-side, not a code bug): `sync` failed once with `CBErrorDomain Code=14 "Peer removed pairing information"` - a macOS CoreBluetooth-level error, not from our code, most likely caused by the Pendant's bonding state shifting after continued use with the official phone app. Resolved itself after restarting the Pendant/toggling the Mac's Bluetooth - no code change applicable here, this is real-world Bluetooth state, not something to engineer around.

Both environment fixes verified via the full test suite (25 passing) and are generically useful for any future Mac this gets installed on, not just this one.

**2026-10-02 follow-up - third environment issue, root cause actually confirmed (not Python 3.14):** with the opus fix in place, `combine-audio` worked end-to-end for real on the client's Mac (confirmed via the GUI). `transcribe` then failed with `open() got an unexpected keyword argument 'metadata_errors'`. Initially suspected Python 3.14 incompatibility (this Mac's `python3` resolves there) and had the client recreate `.venv` with `python3.12` explicitly - the *exact same* error still occurred even with a clean Python 3.12.14 venv (full traceback from the client confirmed this), disproving that theory.

Reproduced independently (Windows, no hardware needed) and found the real cause: `faster-whisper`'s `audio.py` calls `av.open(file, mode="r", metadata_errors="ignore")` - a parameter PyAV's own API documents on `av==12.3.0` but has since removed as of a `v13+` rewrite. `requirements.txt` only pinned `faster-whisper>=1.0.0` with no constraint on `av` at all (it's a transitive dependency), so pip happily installed the newest `av` (19.0.0 at time of testing), which no longer accepts `metadata_errors` - a genuine upstream incompatibility between the latest `faster-whisper` release and the latest `PyAV` release, unrelated to which Python version is used. Confirmed the fix by installing `av==12.3.0` in an isolated venv and running `faster_whisper.audio.decode_audio()` directly against a real WAV file - succeeds cleanly.

Pinned `av<13` in `requirements.txt` with a comment explaining why. Client's venv can stay on `python3.12` (no downside to that pin, and 3.11-3.13 is still the right range to recommend generally), just needs `pip install -r requirements.txt` again to pick up the corrected `av` version.

**Hours so far:** ~3-4 sessions (initial build-out, hardware-informed protocol fixes, the hour-16 checkpoint, this final review + address-persistence fix, and the web GUI addition). Still well under the 30-hour cap.

---

## 12. Rememo AI multi-platform scope

**Product name:** Rememo AI. The client approved this scope. Sections 1 to 11 above describe the original Mac tool and remain accurate for it; the Section 3 non-goals no longer apply to Rememo AI.

**Goal:** turn the working Mac tool into a multi-platform product. A Pendant syncs over BLE to a Mac, iPhone or Android uploader, every recording is uploaded automatically to a cloud API, the cloud stores, decodes and transcribes it, and a web app lets the user browse days and date ranges, read transcripts, play and download audio, and export. Full plan: `docs/MULTIPLATFORM_PLAN.md`. Step-by-step: `docs/START_HERE.md` and `docs/prompts/`.

**Architecture:**

```
Pendant --BLE--> Mac app (pendant/, + upload) ---\
Pendant --BLE--> iOS / Android app (mobile/) ------> Cloud API (server/) --> Storage + Transcription
                                                              |
                                                     Web app (web/)
```

Mac, iOS and Android apps are thin: BLE, a local queue, upload. Decoding, transcription and search run on the server (the existing Python modules move there unchanged).

**Stack decisions:**
- Server: FastAPI, PostgreSQL, Redis and RQ, S3-compatible object storage, faster-whisper
- Web: Next.js
- Mobile: Flutter (iOS and Android)

**Repo layout:**
- `pendant/`, `proto/`, `tests/`, `*.command`: existing Mac tool. Do not modify or move without an explicit task.
- `server/`: cloud backend
- `web/`: web app
- `mobile/`: Flutter app
- `docs/`: plans, prompts, design tokens; `docs/wireframes/` for images

**Rules that apply to every platform:**
- The Section 4 Hard Safety Rules apply to all platforms (Mac, iOS, Android, server tooling). Read-only, no reset, no erase, no rekey, no firmware, no pairing changes.
- Never send any Pendant command outside the allowlist in `pendant/protocol.py` (`get_device_info`, `get_device_status`, `set_current_time`, `download_flash_pages` in batch mode). New platforms hard-code the same allowlist.
- BLE control writes must be write-with-response. MTU 498. Download idle timeout 30 seconds.
- No Limitless branding: no name, logo or copied assets anywhere in Rememo AI.
- Audio and transcripts are private: private storage bucket, signed URLs, TLS, per-user isolation. Real recordings (`data/`) and secrets (`.env`) are never committed or pasted into prompts.

**Freeing a full Pendant (Section 9 decision; client and the developer approved erasing the red Pendant after its backup was verified 2026-12-06):** the one destructive command allowed is deleting a single flash page by index. It is NOT in `ALLOWED_COMMANDS` and `create_command()` still refuses it; only `PendantProtocol.create_delete_page_command(index, confirm="ERASE")` builds it, `PendantClient.delete_page()` sends it, and only `pendant/erase_pages.py` calls that. `python -m pendant.cli free-storage` is a read-only dry run; `--delete N` (needs a typed ERASE) deletes the N OLDEST pages only if every page on the device is remembered as downloaded and every recording passed `verify-backup` with audio decoded (recordings with no audio at all are tolerated and counted). First use `--delete 1`: it writes `data/erase_proof.json`; larger batches (max 500) refuse without a successful proof, and after every page the status must show `free` +1 and `newest` unchanged or it stops. `ClearPendantStorage`, factory reset, rekey and firmware are never built. Not yet tried on real hardware: the device's real behaviour for DeleteFlashPage is unverified, which is why the one-page proof exists.

**Automatic deleting (client said yes via the developer, 2026-12-14):** the Mac GUI has an opt-in "Automatic mode" (off by default, needs a typed ERASE). After a clean sync with nothing waiting to upload it deletes the OLDEST pages only when ALL hold: `erase_pages` gates pass, `pendant/safe_delete.py` finds the recording saved locally, dated before today (today's recordings are never deleted), and `/v1/ingest/check` confirms the cloud holds every page (recordings from before the saved upload start date, i.e. never meant for the cloud, need only the verified local backup; decided 2026-12-14). It stops at the first page failing any rule and does its own 1-page proof first. Still not built: ClearPendantStorage, factory reset, rekey, firmware.

### Phase status

- [x] Step 1: Repo structure and CLAUDE.md files (`docs/prompts/01-repo-setup.md`)
- [ ] Step 2: BLE spike on iPhone and Android (`docs/prompts/02-ble-spike.md`)
- [ ] Step 3: Cloud server (`docs/prompts/03-server-phase1.md`)
- [ ] Step 4: Mac app upload step (`docs/prompts/04-mac-upload.md`)
- [ ] Step 5: Web app MVP (`docs/prompts/05-web-mvp.md`)
- [ ] Step 6: Mobile app, only if the spike passed (`docs/prompts/06-mobile-app.md`)
