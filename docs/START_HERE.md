# Rememo AI: Start Here

Everything you need to begin building. Read top to bottom once, then follow the order in Section 6.

## 1. One-time Mac setup (about 1 hour, mostly downloads)

Run in Terminal, one block at a time.

```bash
xcode-select --install
# Install Xcode from the Mac App Store, open it once, accept the license, then:
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch

brew install --cask flutter
brew install --cask android-studio
brew install --cask docker
brew install cocoapods node@22 python@3.12 ffmpeg opus protobuf gh git

dart pub global activate protoc_plugin
echo 'export PATH="$PATH:$HOME/.pub-cache/bin"' >> ~/.zshrc && source ~/.zshrc

flutter doctor
flutter doctor --android-licenses
```

`flutter doctor` must show green ticks for Flutter, Android toolchain, Xcode, Connected device. Fix whatever it complains about before moving on. If you get stuck, paste the full output to Claude.

Android Studio: open it once, let it install the Android SDK, then Settings > Languages and Frameworks > Android SDK, install a recent platform and "Command-line Tools".

VS Code extensions: Flutter (installs Dart), Python, Docker, ESLint, Tailwind CSS IntelliSense, GitLens.

## 2. Phones (real devices only, simulators have no Bluetooth)

iPhone: Settings > Privacy and Security > Developer Mode > On (restarts the phone). Plug in with USB, tap Trust.
Android: Settings > About phone > tap Build number 7 times > Developer options > USB debugging On. Plug in, accept the prompt.

A free Apple ID is enough for the BLE spike (Xcode > Settings > Accounts > add your Apple ID). The paid Apple Developer account ($99/year) is only needed later for TestFlight and the App Store.

## 3. Where the project lives

Do NOT build the mobile app inside `/Volumes/Work/freelancing work/Limitless ` (external drive, spaces and a trailing space in the folder name). Xcode, CocoaPods and Flutter can fail with signing and permission errors there.

Use an internal-disk folder with no spaces:

```bash
mkdir -p ~/Projects && cd ~/Projects
git clone https://github.com/girlflipwebsite-spec/limitless-pendant.git rememo-ai
cd rememo-ai
git checkout -b rememo-multiplatform
code .
```

Confirm with the client that the new work can live in this same repo on a new branch. If not, create a new private repo and copy the code in.

Copy these kit files into the repo's `docs/` folder (`docs/START_HERE.md`, `docs/prompts/*.md`) and commit them first.

## 4. Vibe coding workflow (VS Code + Claude Code)

- VS Code is open on the repo root. Use the integrated terminal (Ctrl+backtick), run `claude` there.
- One task per Claude Code session. Finish, test, commit, then `/clear` before the next task.
- Start every big task in plan mode (Shift+Tab until it says plan). Read the plan, correct it, then let it build.
- Use the short pasteable line: "Read docs/prompts/02-ble-spike.md and do it." The file holds the full prompt.
- One branch per task: `git checkout -b feat/server-ingest`. Merge into `rememo-multiplatform` only after you tested it.
- Commit small and often. If something breaks: `git diff`, then `git restore <file>` or `git reset --hard` back to the last good commit.
- Per-folder instruction files keep Claude on the rails: root `CLAUDE.md`, `server/CLAUDE.md`, `web/CLAUDE.md`, `mobile/CLAUDE.md`. Prompt 01 creates them.
- Never paste secrets into prompts. Secrets live in `.env` files that are gitignored. Only `.env.example` is committed.
- Real recordings (`data/`) are private conversations. They stay gitignored and never go into prompts or screenshots.
- After Claude says "done", you still run it. Tests passing is not the same as working on the phone.
- Xcode is for: signing, capabilities (Background Modes), running on iPhone, archive and TestFlight. Everything else is VS Code.

## 5. Design tokens (from the wireframes)

Font: Inter. Background `#F6F6F3`, card `#FFFFFF`, border `#E4E4DE`, ink `#15171A`, muted text `#5B6068`, accent `#0F766E`, accent light `#E3F1EF`, warning text `#9A4A06`, warning bg `#FFF7E6`, danger `#B3261E`. Touch targets at least 44px. Radius: cards 14px, buttons 10 to 12px.

Wireframes are in the claude.ai canvas. Export each artboard as PNG (or take screenshots) into `docs/wireframes/` so Claude Code can read them. Names: `m1-today.png`, `m2-detail.png`, `m3-pendant.png`, `m4-settings.png`, `w1-day.png`, `w2-export.png`.

## 6. Order of work

| Step | What | Prompt file | Done when |
|---|---|---|---|
| 1 | Repo structure and CLAUDE.md files | `docs/prompts/01-repo-setup.md` | folders exist, commits made |
| 2 | BLE spike on iPhone and Android | `docs/prompts/02-ble-spike.md` | overnight logs collected |
| 3 | Cloud server (runs in parallel with step 2) | `docs/prompts/03-server-phase1.md` | `docker compose up` works, tests pass, real recordings imported |
| 4 | Mac app upload step | `docs/prompts/04-mac-upload.md` | a real Pendant sync appears in the server |
| 5 | Web app MVP | `docs/prompts/05-web-mvp.md` | login, day view, player, export work |
| 6 | Mobile app (only if spike passed) | `docs/prompts/06-mobile-app.md` | Android then iOS builds sync and upload |

## 7. How to run the BLE spike overnight

1. Charge both phones. Turn off the official Limitless app on any phone near the Pendant (the Pendant talks to one device at a time). Close the Mac app too.
2. Install the spike on the iPhone and the Android phone. Open each, tap Connect, then Sync. Confirm the log shows pages arriving.
3. Leave the apps in the background (do not force quit), phone locked, Pendant in range, phones plugged in. Do the iPhone test and the Android test on separate nights so they do not fight over the Pendant.
4. Next morning, open each app and tap Share Log. Save both logs.
5. Questions to answer from the log: did it stay connected, how many reconnects, did a sync still work after hours in the background, what was the longest gap with no connection.
6. Send both logs to Claude to decide: stay on Flutter for BLE, or write a small native Swift or Kotlin BLE layer.

## 8. Hard rules that apply to every prompt

- The Pendant is irreplaceable. Only these commands may ever be sent: `get_device_info`, `get_device_status`, `set_current_time`, `download_flash_pages` (batch mode). No reset, no erase, no rekey, no firmware, no pairing commands.
- Control characteristic writes must be write-with-response. MTU 498. Download idle timeout 30 seconds.
- Do not use the Limitless name, logo or copied assets anywhere in Rememo AI.
- Audio and transcripts are private. Private storage bucket, signed URLs, TLS, per-user isolation.
