# Prompt 02: BLE spike (Flutter, iOS and Android)

Purpose: find out if background BLE is reliable before building any UI. Throwaway code.
Needs: Flutter, Xcode, Android Studio, a real iPhone and a real Android phone (see START_HERE).

```
Read CLAUDE.md (especially Section 4), proto/pendant.proto, pendant/protocol.py, pendant/ble_client.py and mobile/CLAUDE.md first.

Safety rules apply to all code you write: only get_device_info, get_device_status, set_current_time and download_flash_pages (batch mode) may ever be sent to the Pendant. Never add reset, erase, rekey, firmware or pairing commands.

Build a throwaway Flutter spike in mobile_spike/ (iOS and Android). Bundle id com.hustlygrow.rememo.spike. One screen: a scrolling log view, Connect, Sync, Share Log buttons. No other UI.

BLE:
- flutter_blue_plus. Service 632de001, control characteristic 632de002, notify characteristic 632de003.
- Control writes MUST be write-with-response. Request MTU 498.
- Generate Dart protobuf code from proto/pendant.proto (protoc with protoc_plugin; put the generated code in mobile_spike/lib/gen and document the command).
- Port from protocol.py: the BLE envelope (index, ble_fragment_seq, num_fragments), fragment reassembly, building ServerCommandMsg for the four allowed commands, parsing PendantAllMsg responses and FlashPage audio extraction. Add a unit test for envelope round trip and fragment reassembly using bytes from tests/test_protocol.py.
- Put ALL BLE access behind an abstract class PendantTransport (connect, disconnect, write, notifications stream, connection state stream) so a native implementation can replace it later.

Flow on Sync: connect, set_current_time, get_device_status, get_device_info, then download_flash_pages in batch mode. A download ends after 30 seconds with no new page. Log: page count, bytes of codec_beamforming_data, and flag any encrypted_codec_beamforming_data loudly. Keep a local set of seen page keys (session, run, seq) so a second sync reports "new" vs "already seen".

Background behavior:
- Android: foreground service with a persistent notification and automatic reconnect with exponential backoff (cap 60 s).
- iOS: UIBackgroundModes bluetooth-central, CoreBluetooth state restoration with a restore identifier, NSBluetoothAlwaysUsageDescription text, and a connect request that never times out so iOS reconnects when the Pendant comes in range.

Logging: every connect, disconnect, reconnect attempt, sync start and end, with an ISO timestamp, written to a file in the app documents folder and shown on screen. Share Log button shares that file.

Add a ReplayTransport implementation of PendantTransport that replays a fixture (data/fixtures/*/notifications.jsonl from prompt 02a, copied into mobile_spike/assets/fixtures/) with a "Replay fixture" button, so the whole protocol and sync flow can be tested on a phone with no Pendant. A unit test must replay the fixture and compare the produced recordings with expected.json.

The developer has NO Pendant. The client does. So also make the app easy to hand over:
- Show the app version and build number at the top of the log and in every shared log file.
- Share Log shares one file in one tap.
- In the README add exact steps to produce (a) a release APK (flutter build apk --release) the client can install, and (b) an iOS archive uploaded to TestFlight (Xcode: Product > Archive > Distribute App > TestFlight), noting that TestFlight needs the paid Apple Developer account.
- The client instructions live in docs/CLIENT_TEST_GUIDE.md. Do not duplicate them, but tell me if the app behavior needs the guide changed.

Do not upload anything anywhere.

Finish by writing mobile_spike/README.md with exact steps: flutter pub get, how to run on a real Android phone, how to open ios/Runner.xcworkspace in Xcode, set the Team for signing, enable Background Modes (Uses Bluetooth LE accessories), run on a real iPhone, and which logs to send back. Then run flutter analyze and flutter test and report the results.
```
