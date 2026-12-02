# mobile/ instructions

Read the root `CLAUDE.md` first. Section 4 safety rules and Section 12 Rememo AI scope apply here with full force: this app talks directly to the irreplaceable Pendant.

## Stack

Flutter (iOS and Android), `flutter_blue_plus` for BLE, `protobuf` Dart package (code generated from `proto/pendant.proto`), `drift` for the local upload queue.

## Folder conventions

- `lib/ble/`: ALL Bluetooth code lives behind a `PendantTransport` abstraction (interface plus a `flutter_blue_plus` implementation and a fake for tests). Nothing outside `lib/ble/` imports `flutter_blue_plus`.
- `lib/protocol/`: envelope framing, fragment reassembly, generated protobuf, and the command allowlist.
- `lib/data/`: drift database and the upload queue. `lib/api/`: cloud API client. `lib/ui/`: screens and widgets.
- Wireframes: `docs/wireframes/` (`m1-today.png`, `m2-detail.png`, `m3-pendant.png`, `m4-settings.png`).

## Pendant rules (non-negotiable)

- Only these commands may ever be built or sent: `get_device_info`, `get_device_status`, `set_current_time`, `download_flash_pages` (batch mode). Hard-code the allowlist and make the command builder refuse anything else. Same as `pendant/protocol.py`.
- Control characteristic writes must be write-with-response. MTU 498. Download idle timeout 30 seconds.
- Dedupe pages by `session + run + seq` and ask the server (`POST /v1/ingest/check`) before uploading.
- No reset, erase, rekey, firmware or pairing commands, ever.

## How to run and test

```bash
flutter pub get
flutter analyze          # must be clean
flutter test
flutter run              # needs a REAL phone, simulators have no Bluetooth
```

## Code style

- `flutter analyze` must report no issues before every commit.
- Background BLE: Android foreground service, iOS `bluetooth-central` plus state restoration. Design sync as catch-up based.
- Show a clear "connected elsewhere" message when another app holds the Pendant.

## Never do

- Put secrets, API keys or signing keystores (`*.keystore`, `*.jks`) in the repo.
- Import BLE libraries outside the transport layer, or send any command outside the allowlist.
- Use Limitless name, logo or copied assets.
- Commit real recordings or logs containing conversation content.
