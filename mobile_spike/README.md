# Rememo BLE spike (throwaway)

Purpose: find out whether background Bluetooth to the Pendant is reliable on a real iPhone and a real Android phone, before any real UI is built. One screen: a scrolling log and four buttons (**Connect**, **Sync**, **Replay fixture**, **Share Log**). The code is disposable; the protocol port and the `PendantTransport` boundary are what step 6 will reuse.

Bundle id / application id: `com.hustlygrow.rememo.spike`. Nothing is uploaded anywhere.

## Safety (CLAUDE.md Section 4, mobile/CLAUDE.md)

- Only `get_device_info`, `get_device_status`, `set_current_time` and `download_flash_pages` (batch mode) can ever be built. `CommandBuilder.create()` in `lib/protocol/commands.dart` throws for anything else, and `test/protocol_test.dart` proves reset, erase, unpair, BLE-pair, firmware and encryption-key commands are refused. There is no way to request real-time download mode.
- Control writes are write-with-response. MTU 498 is requested on Android (iOS negotiates its own; the log prints what it got).
- The app never decrypts anything. If a page arrives in `encrypted_codec_beamforming_data` the log shows a loud `!!! ENCRYPTED AUDIO DETECTED` line.
- The log holds counts, states and errors only: no audio, no conversation content.

## Layout

```
lib/ble/        PendantTransport (abstract), BleTransport (flutter_blue_plus; the ONLY file importing it),
                ReplayTransport, ConnectionSupervisor (reconnect with exponential backoff, cap 60 s)
lib/protocol/   envelope + fragment reassembly, command builder + allowlist, response/audio parsing
lib/gen/        generated protobuf (do not edit)
lib/sync/       SyncEngine, recording assembly, seen-page set, expected.json comparison
lib/log/        file + on-screen logger
lib/background/ Android foreground service
assets/fixtures/synthetic/   replay fixture (fake audio, see below)
tool/make_synthetic_fixture.py
```

## Dependency note: flutter_blue_plus is pinned to 1.36.8

`flutter_blue_plus` 2.x (Oct 2025 onward) requires a **paid commercial license** for any for-profit use and forces `connect()` callers to declare a `License`. Rememo AI is a commercial product, so declaring the free tier would be false. Versions up to 1.36.8 are BSD-3 and free for any use (see the package's `NOTICE.md`), so `pubspec.yaml` pins `1.36.8`. Decision for the client/owner before step 6: stay on 1.36.8, buy the commercial license, or switch BLE library. Do not bump the pin without deciding.

## Setup

```bash
cd mobile_spike
flutter pub get
flutter analyze     # clean
flutter test        # 27 tests, no phone needed
```

### Regenerate the Dart protobuf code (only if proto/pendant.proto changes)

```bash
dart pub global activate protoc_plugin 25.1.0
export PATH="$PATH:$HOME/.pub-cache/bin"
cd mobile_spike
protoc --proto_path=../proto --dart_out=lib/gen ../proto/pendant.proto
```

### Regenerate the synthetic fixture (only if its generator changes)

```bash
pip install protobuf            # from the repo root, any venv
python mobile_spike/tool/make_synthetic_fixture.py
```

`expected.json` is computed by the Mac tool's own Python code (`pendant/protocol.py`, `pendant/audio_store.py`), so the Dart code is checked against the reference implementation.

## Run on a real Android phone

1. Phone: Settings > About phone, tap Build number 7 times; Settings > Developer options > enable **USB debugging**. Plug in and accept the prompt.
2. `flutter devices` should list the phone, then `flutter run`.
3. In the app tap **Connect**. Allow **Nearby devices** (Bluetooth) and **Notifications** when asked. The first connect scans for the Pendant (up to 15 s), saves it, then connects. A persistent notification "Keeping the Pendant connected" appears: that is the foreground service, leave it.
4. Wait for `Connected to Pendant`, then tap **Sync**.

## Run on a real iPhone

Simulators have no Bluetooth; use a real phone.

1. `open ios/Runner.xcworkspace` (opens Xcode).
2. Select the **Runner** project > **Runner** target > **Signing & Capabilities**. Tick **Automatically manage signing** and choose your **Team**. If Xcode says the bundle id is taken, change it to a unique one and note that.
3. Same tab, **Background Modes** should already list **Uses Bluetooth LE accessories** (the `bluetooth-central` key is already in `Info.plist`). If it is missing, click **+ Capability**, add **Background Modes** and tick **Uses Bluetooth LE accessories**.
4. Plug in the iPhone, trust the computer, pick the phone as the run destination, press Run. First launch on the phone: Settings > General > VPN & Device Management > trust your developer certificate.
5. Tap **Connect**, allow Bluetooth, wait for `Connected to Pendant`, tap **Sync**.

## How the background behaviour works

- **Connect** starts a supervisor that connects and, whenever the link drops or an attempt fails, retries with exponential backoff 1, 2, 4, 8, 16, 32, 60 s (capped at 60 s). Every connect, disconnect, attempt and backoff is logged.
- Tapping Connect once also writes a flag, so after the app is relaunched (iOS state restoration, Android process restart) it **resumes connecting by itself** and logs `Resuming automatic connection`.
- **Android**: foreground service of type `connectedDevice` with a persistent notification keeps the process alive. Some phones (Samsung, Xiaomi, Huawei, OnePlus) additionally kill background apps: set the app's battery usage to **Unrestricted**.
- **iOS**: `UIBackgroundModes = bluetooth-central`; CoreBluetooth state restoration is switched on (`FlutterBluePlus.setOptions(restoreState: true)`, restore identifier `flutterBluePlusRestoreIdentifier`, fixed by the plugin); the connect request uses `autoConnect` and **never times out**, so iOS completes it whenever the Pendant comes into range. Do not force-quit the app from the app switcher: iOS will not relaunch a force-quit app.
- Sync does **not** run automatically after a reconnect: this spike only measures whether the link survives. Tap **Sync** manually.
- A download ends 30 s after the last page (60 s are allowed for the first page to appear, as in the Mac tool). A dropped link mid-download is logged and the pages received so far are kept.
- Page keys (session, run, seq) are remembered in `seen_pages.json`, so a second sync logs `new=0 already_seen=N`.

## Replay fixture (no Pendant needed)

The **Replay fixture** button feeds a recorded notification stream through the same parsing and sync code, compares the result with `expected.json`, and logs `Replay RESULT: MATCHES expected.json` (or `MISMATCH` with the differences). It then replays a second time on the same seen-set and logs `new=0`. It uses a separate in-memory seen-set, so it never affects real sync state.

The bundled fixture, `assets/fixtures/synthetic/`, is **synthetic**: real wire format, real fragmenting, one duplicate page, one corrupt page, one recording with an unset device clock, but **fake audio bytes**. `flutter test` runs every folder under `assets/fixtures/` that has `notifications.jsonl` and `expected.json`.

### Adding a real capture (from prompt 02a)

1. Copy `data/fixtures/<timestamp>/` to `mobile_spike/assets/fixtures/<name>/`. Only commit it if the recording was a scripted test, never private audio.
2. Add `- assets/fixtures/<name>/` to `assets:` in `pubspec.yaml` (Flutter does not recurse).
3. `flutter test`. The comparison accepts either a list of recordings or `{"recordings": [...]}` and tolerates a few alternative key names (`page_count`/`pages`, `opus_bytes`/`opus_byte_length`); if 02a's `expected.json` names things differently, adjust `lib/sync/expected.dart`.

## Hand-over to the client (the developer has no Pendant)

The app version and build number appear on the first line of the on-screen log and at the top of every shared log file. **Bump the build number for every hand-over** so logs can be matched to builds.

### (a) Android release APK

```bash
cd mobile_spike
flutter build apk --release --build-number 2    # pick the next number each time
```

Send `build/app/outputs/flutter-apk/app-release.apk` (about 20 to 50 MB) by any file-sharing link. The client taps it on the phone and allows "Install unknown apps" for their browser or Files app. (This build is signed with the debug key, which is fine for sideloading; do not put a keystore in the repo.)

### (b) iOS archive to TestFlight

**TestFlight needs the paid Apple Developer Program account (US$99 per year).** The free tier cannot distribute to other people's phones.

1. One time, in App Store Connect: My Apps > **+** > New App, platform iOS, bundle id `com.hustlygrow.rememo.spike` (register the id under Certificates, Identifiers & Profiles first if it is not in the list).
2. `open ios/Runner.xcworkspace`, set the **Team** under Signing & Capabilities.
3. In Xcode set the run destination to **Any iOS Device (arm64)**.
4. **Product > Archive**. When the Organizer opens: **Distribute App > TestFlight & App Store (App Store Connect) > Distribute**, keep the defaults and upload.
5. In App Store Connect > TestFlight, wait for processing (about 10 to 30 minutes), then add the client as an Internal Tester (they must be a user on the account) or create an External group and send the public/invite link. The client installs TestFlight from the App Store and opens the invite.
6. Every upload needs a higher build number: `flutter build ios --release --build-number 2` before archiving (or edit the build number in Xcode).

Command-line alternative to steps 3 and 4: `flutter build ipa --build-number 2`, then upload `build/ios/ipa/*.ipa` with the **Transporter** app.

## Which logs to send back

After each test, tap **Share Log** (one file, one tap) and send that single `rememo_spike_log_*.txt`. For the overnight test also say whether the Pendant had to be tapped or the app opened for it to reconnect. If anything crashes, add a screenshot of the error.

What to look for in the log: `Connected to Pendant`, `Disconnected from Pendant`, `Reconnect attempt N`, `Retrying in Ns`, `Sync started` / `Sync finished`, `pages= new= already_seen= opus_bytes=`, any `WARNING` or `!!! ENCRYPTED`.

## What was and was not verified

Verified on the dev machine: `flutter analyze` clean, `flutter test` (protocol, golden command bytes vs the Python tool, fragment reassembly, allowlist, fixture replay vs `expected.json`, reconnect backoff, logger), `flutter build apk --debug`, `flutter build ios --debug --no-codesign`, merged Android manifest contains the foreground service and permissions.

**Not verified (needs real phones and a real Pendant):** actual BLE connect/notify on either OS, Android foreground-service survival overnight, iOS state restoration and background reconnect, permission prompt behaviour on specific phone models, the real MTU values. That is exactly what the client tests are for.
