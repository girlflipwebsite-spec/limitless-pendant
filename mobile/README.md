# mobile/

Rememo AI mobile app (iOS and Android): talks BLE to the Pendant, keeps a local
queue, uploads to the cloud.

**Status: not built yet.** Starts with the BLE spike
(`docs/prompts/02-ble-spike.md`); the full app (`docs/prompts/06-mobile-app.md`)
only proceeds if the spike passes. See `docs/MULTIPLATFORM_PLAN.md` Section 4.

## Planned stack

Flutter, flutter_blue_plus, drift (local queue), protobuf (Dart).

## How to run

Not available yet. Real phones are required for BLE (simulators have no
Bluetooth). Once built: `flutter run` on a connected device.

See `mobile/CLAUDE.md` for conventions.
