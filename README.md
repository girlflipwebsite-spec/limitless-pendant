# Limitless Pendant - Local Tool

**A complete, step-by-step manual for setting up and testing this tool on your Mac.**

Connects directly to your Limitless Pendant over Bluetooth, downloads
recordings, saves them on your Mac organized by date, transcribes them, and
produces one clean daily transcript file you can paste or upload into
ChatGPT. No Limitless cloud account needed.

This tool is **read-only** with respect to the device: it never deletes
recordings, resets, or reconfigures the Pendant, and it never touches the
official Limitless app. See `CLAUDE.md` Section 4 for the full safety rules
this project follows if you want the details.

## Contents

1. [What you'll need](#1-what-youll-need)
2. [One-time setup](#2-one-time-setup)
3. [First run: connecting to the Pendant](#3-first-run-connecting-to-the-pendant)
4. [Downloading recordings](#4-downloading-recordings)
5. [Transcribing recordings](#5-transcribing-recordings)
6. [Everyday use (the one-button way)](#6-everyday-use-the-one-button-way)
7. [Command reference](#7-command-reference)
8. [Where your files live](#8-where-your-files-live)
9. [Troubleshooting](#9-troubleshooting)
10. [FAQ](#10-faq)
11. [Getting help](#11-getting-help)

---

## 1. What you'll need

- A Mac (any recent macOS version)
- Your Limitless Pendant, charged
- Access to this private repo: `https://github.com/girlflipwebsite-spec/limitless-pendant`
  (you'll need a GitHub account invited as a collaborator - ask if you don't have one yet)
- About 15 minutes for one-time setup

## 2. One-time setup

Open the **Terminal** app (Applications > Utilities > Terminal, or search
"Terminal" in Spotlight). Every command below is typed into Terminal and
followed by Enter.

### 2.1 Check Python

```bash
python3 --version
```

You need a version between **3.11 and 3.13**. If it shows something
outside that range (missing, older than 3.11, or 3.14+ - a few of our
dependencies aren't compatible with brand-new Python versions yet), install
3.12 specifically:
- Easiest: download the 3.12 installer from
  [python.org/downloads](https://www.python.org/downloads/) and run it like
  any app
- Alternative if you use Homebrew: `brew install python@3.12`, then use
  `python3.12` instead of `python3` in the next step

### 2.2 Get the code

```bash
git clone https://github.com/girlflipwebsite-spec/limitless-pendant.git
cd limitless-pendant
```

This creates a `limitless-pendant` folder and moves your Terminal into it.
**Stay in this folder for every command below** - if you close Terminal and
reopen it later, run `cd limitless-pendant` again first (or `cd path/to/limitless-pendant` if you're not in your home folder).

Whenever you're told there's an update, come back to this folder and run:
```bash
git pull
```

### 2.3 Install the audio library

```bash
brew install opus
```

(If you don't have Homebrew, install it first from [brew.sh](https://brew.sh) - it's one copy-pasted command on that page.)

### 2.4 Install the Python dependencies

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

(If `python3 --version` showed something outside 3.11-3.13 in step 2.1,
use that specific version here instead - e.g. `python3.12 -m venv .venv` -
so the virtual environment doesn't inherit a Python version our
dependencies don't support yet.)

The `source .venv/bin/activate` step needs to be run **every time you open a
new Terminal window** before running any `python3 -m pendant.cli ...`
command below. You'll know it worked because your prompt line gets a
`(.venv)` prefix.

### 2.5 About pairing - there's nothing to do here

You do **not** need to manually pair the Pendant in System Settings first,
and it likely won't even show up there as something to "Connect" to (it's
not a headset-style Bluetooth device - it only speaks a custom protocol).
This matches how the official Limitless mobile app works too: you never
pre-pair it in your phone's Bluetooth settings either, the app just connects
to it directly.

So there's no separate pairing step - `scan` and `status` in Section 3
handle discovery and connection themselves. If macOS ever pops up a
one-time Bluetooth pairing/passkey confirmation while `status` or `info` is
running, accept it - that's expected and is macOS bonding with the device
automatically in the background.

Setup is done. Move to Section 3.

---

## 3. First run: connecting to the Pendant

This is the most important part to test carefully - it confirms the basic
connection works before we try anything else. Do these one at a time, in
order, and don't skip ahead if one fails.

Make sure you're in the `limitless-pendant` folder with the virtual
environment active (prompt shows `(.venv)` - if not, run
`source .venv/bin/activate`).

### 3.1 Scan

```bash
python3 -m pendant.cli scan
```

**What should happen:** within about 10 seconds, you'll see a list of nearby
Bluetooth devices, with something like this for the Pendant:

```
Pendant devices found:
  XX:XX:XX:XX:XX:XX  Pendant  (RSSI -50)  [name match]

Saved as the address to use for other commands: XX:XX:XX:XX:XX:XX
(You don't need to do anything else - this is remembered automatically.)
```

That's it - nothing to copy or type. `scan` remembers the address on its own
(saved to `data/pendant_address.txt`), so every other command, including
double-clicking `Sync Pendant.command`, just works from here on. You only
need to run `scan` again if you ever use a different Pendant.

**If no Pendant is found:** make sure it's powered on and awake (tap it),
and that it isn't currently connected to your phone via the official
Limitless app - see [Troubleshooting](#9-troubleshooting).

### 3.2 Status

```bash
python3 -m pendant.cli status
```

**What should happen:** a short report like:

```
Recording: False
Storage used: 12%
Wifi connected: False
Battery: 84% (charging=False)
```

### 3.3 Info

```bash
python3 -m pendant.cli info
```

**What should happen:**

```
Firmware: 1.1.20 b312ca1efaaa
MAC address: fe8618c23cc0
```

### 3.4 What to send back

Whatever happens - success, an error message, or it just hanging - **please
report back with:**
- Whether `scan` found the device
- Whether `status` and `info` printed real values, or hung, or errored
- Attach the newest 3 files under the `data/logs/` folder (every command
  saves its own log there automatically, so you don't need to copy-paste
  from Terminal - just find those files in Finder and send them)

This tells us whether the Pendant responds to commands over a direct BLE
connection from a Mac at all - the first thing this project needs to
confirm.

---

## 4. Downloading recordings

Once `status` and `info` both work, you can download what's stored on the
device:

```bash
python3 -m pendant.cli sync
```

**What should happen:** it syncs the clock, downloads everything on the
device not already saved, and reports something like:

```
Pages received: 340
  new: 340  already downloaded: 0
Recordings saved: 3
  session 4 run 0: 120 pages -> data/recordings/2026-09-12/143201_s4r0.opus
  ...
```

Running `sync` again later only pulls new recordings since last time - it
never deletes anything from the device.

### If you see an "ENCRYPTED" warning

**Stop and send that log back before doing anything else.** It looks like
this:

```
    [!] this recording's audio is ENCRYPTED. Decrypting it requires
    injecting a new key onto the device (a 'rekey'), which the project's
    safety rules say NOT to do without discussing it with you first...
```

This means this specific Pendant has audio encryption turned on. Fixing that
requires a decision about the device (see `CLAUDE.md` Section 7.4/9) - please
don't run any further commands until that's been discussed.

### If it's not encrypted

You'll have `.opus` files under `data/recordings/<date>/`. Confirm one plays
back correctly:

```bash
python3 -m pendant.cli decode data/recordings/2026-09-12/143201_s4r0.opus
```

This creates a matching `.wav` file next to it - double-click it in Finder
to play it in QuickTime, and confirm the audio sounds right and roughly
matches when you actually recorded it.

---

## 5. Transcribing recordings

Once you've confirmed recordings download and play correctly:

```bash
python3 -m pendant.cli transcribe 2026-09-12
```

(replace the date with the one you want). The first time you run this it
will download a small speech-recognition model (one-time, needs internet;
after that, transcription itself runs fully offline on your Mac).

This writes one clean transcript file to `data/transcripts/2026-09-12.md`,
combining every recording from that day in order, with timestamps - ready to
paste or upload into ChatGPT.

**For a whole week, month, or any date range**, add `--to`:

```bash
python3 -m pendant.cli transcribe 2026-09-01 --to 2026-09-30
```

This combines every day in that range into one file,
`data/transcripts/2026-09-01_to_2026-09-30.md`, with a heading per day. Days
with no recordings in that range are just skipped, not an error.

### Want to listen back instead of reading?

```bash
python3 -m pendant.cli combine-audio 2026-09-12
python3 -m pendant.cli combine-audio 2026-09-01 --to 2026-09-30
```

Same idea as `transcribe`, but produces one playable `.wav` file instead of
text - all of that day's (or range's) recordings joined together in order,
with a short pause between each, saved to `data/audio_exports/`. This
doesn't try to recreate real gaps between recordings (those could be hours
long) - it's just the actual recorded audio, back to back.

---

## 6. Everyday use (the one-button way)

Once Sections 3-5 are all confirmed working, day-to-day use is one
double-click:

**Double-click `Sync Pendant.command`** in Finder (inside the
`limitless-pendant` folder). It downloads any new recordings and updates
today's transcript automatically, then tells you where to find it.

(The first time, macOS may warn "unidentified developer" - right-click the
file, choose **Open**, and confirm once; it will run normally after that.
Same for the app below.)

### Prefer clicking over typing dates?

**Double-click `Pendant App.command`** instead. It opens a simple page in
your web browser where you can:
- Click **Sync Pendant**
- Pick a date (or a date range) from a calendar and click **Export** to get
  a transcript or a combined audio file, with a **Download** link when it's
  ready

Nothing here is uploaded anywhere - the page only talks to this Mac
(`127.0.0.1`), the same way the CLI commands do. Close the Terminal window
that opens behind it to stop the server when you're done.

---

## 7. Command reference

All commands that talk to the device need the virtual environment active
(`source .venv/bin/activate`) and `scan` to have been run at least once
(it remembers the address automatically after that).

| Command | What it does | Touches the device? |
|---|---|---|
| `scan` | Lists nearby Bluetooth devices, flags the Pendant | No (listen-only) |
| `status` | Battery %, storage %, recording state | Read-only |
| `info` | Firmware version and MAC address | Read-only |
| `explore` | Lists every service/characteristic on the device (diagnostic) | Read-only |
| `sync` | Downloads new recordings, saves to `data/recordings/` | Read-only download |
| `sync --capture` | Same, and also saves the raw Bluetooth traffic as a test fixture (see 7.1) | Read-only, listens only |
| `sync --replay <fixture folder>` | Runs the sync logic on a saved fixture, no Pendant needed (see 7.1) | No (local files only) |
| `decode <file.opus>` | Converts one recording to a playable `.wav` | No (local file only) |
| `transcribe <YYYY-MM-DD> [--to <date>]` | Builds a transcript for one day, or a combined one for a date range | No (local files only) |
| `combine-audio <YYYY-MM-DD> [--to <date>]` | Joins that day's (or range's) recordings into one playable `.wav` | No (local files only) |
| `login` | Saves the cloud server address + API key (see 7.2) | No |
| `upload [--status]` | Sends saved recordings to your Rememo cloud account | No (local files + internet) |
| `sync --no-upload` | Same as `sync`, but skips the cloud upload | Read-only download |
| `gui` | Opens the browser-based interface (sync + date-based export) | Read-only, same as `sync` |

None of these commands can delete, reset, or reconfigure the Pendant - that
capability doesn't exist in this tool at all (see `CLAUDE.md` Section 4).

### 7.2 Cloud upload (Rememo AI)

Optional. Once set up, every `sync` also uploads new recordings to your Rememo account, where they
are transcribed and show up in the web app. Nothing about this touches the Pendant.

```bash
python -m pendant.cli login        # asks for the server address and your API key (rm_...)
python -m pendant.cli sync         # downloads, then uploads automatically
python -m pendant.cli upload       # upload anything not yet sent (safe to re-run)
python -m pendant.cli upload --status
```

The address and key are saved in `data/rememo_config.json` (never committed). You can also set the
`REMEMO_API_URL` and `REMEMO_API_KEY` environment variables instead. In the browser app
(`gui`) there is a "Cloud upload" checkbox next to Sync and an "Upload now" button.

A failed upload never fails or undoes the download: recordings stay safe on this computer and the
next `upload` (or `sync`) retries them. Progress is tracked in `data/upload_state.json`.

### 7.1 Capturing a test fixture

A fixture is a recording of what the Pendant sent during one sync. It lets
the developer (who has no Pendant) replay a real sync, with real fragmenting
and timing, into the server and the phone apps. Capturing is **listening
only**: it sends nothing extra to the Pendant and changes nothing about what
`sync` sends.

> **WARNING: a fixture contains real audio.** The Pendant hands over
> *everything stored on it*, not just your newest recording. To stop a "test"
> capture from quietly including your whole history, pages that an earlier
> sync already downloaded are **not written** to the capture. So the order
> matters:
>
> 1. Run a normal sync first (double-click `Sync Pendant.command`).
> 2. Then make the scripted test recording (read the script from the test
>    guide, nothing private) and wait 2 minutes.
> 3. Then capture, as below.
>
> If no earlier sync exists the capture can't filter anything and will contain
> everything on the Pendant; the tool prints a loud warning when that happens.
> Only send or commit a fixture that contains nothing but the scripted test
> recording.

Capture (from the project folder, with the virtual environment active):

```bash
python -m pendant.cli sync --capture
```

or, for the launcher and the browser page, set the variable first:

```bash
PENDANT_CAPTURE=1 python -m pendant.cli sync     # same thing
PENDANT_CAPTURE=1 python -m pendant.cli gui      # the Sync button now captures too
```

It writes `data/fixtures/<YYYYMMDD_HHMMSS>/`:

| File | Contents |
|---|---|
| `notifications.jsonl` | every raw Bluetooth message received, `{"t_ms": ..., "hex": "..."}` per line |
| `commands.jsonl` | which commands were sent and when (only the four allowed ones) |
| `meta.json` | tool/Python/bleak versions, MTU, page counts. No Bluetooth address, no account data. `firmware` is `null` unless the device volunteered it, because capturing never sends extra commands |
| `recordings/` | the recordings decoded from the captured pages |
| `expected.json` | what a replay must produce: per recording, session, run, first timestamp, page count, byte length and SHA-256 |

Replay a fixture with no Pendant and no Bluetooth:

```bash
python -m pendant.cli sync --replay data/fixtures/<folder>            # 20x speed
python -m pendant.cli sync --replay data/fixtures/<folder> --replay-speed 1   # real time
python -m pendant.cli sync --replay data/fixtures/<folder> --replay-speed 0   # instant
```

It runs the real sync code, writes to `data/replay_output/` (never into your
real recordings or sync state) and ends with `REPLAY RESULT: MATCHES
expected.json` or lists the differences.

`data/` is excluded from git. To use a fixture in the mobile spike or the
server tests, copy the folder by hand, and only if it is the scripted test.

---

## 8. Where your files live

Everything lives under a `data/` folder inside `limitless-pendant/` (created
automatically, never uploaded anywhere):

```
data/
  recordings/<YYYY-MM-DD>/     original .opus + .wav recordings, one folder per day
  transcripts/<YYYY-MM-DD>.md  the daily transcript, ready for ChatGPT
  audio_exports/               combined .wav files from `combine-audio`
  logs/                        one log file per command you've run
  sync_state.json              tracks what's already been downloaded
  fixtures/                    test captures from `sync --capture` (contain real audio)
  replay_output/               output of `sync --replay` (kept apart from your recordings)
  pendant_address.txt          saved automatically by `scan`
  rememo_config.json           cloud server address + API key (from `login`, never commit)
  upload_state.json            which recordings are already uploaded
```

This whole `data/` folder is yours - back it up however you'd like (Time
Machine, iCloud Drive, copying it elsewhere). It's excluded from git, so it
never gets uploaded to the code repository.

---

## 9. Troubleshooting

- **`sync` fails with "Peer removed pairing information":** macOS and the
  Pendant disagree about their saved Bluetooth connection - usually because
  the Pendant was connected to your phone in the meantime. Nothing is wrong
  with the Pendant or your recordings. The tool now prints this same advice
  itself. To fix:
  1. Turn off Bluetooth on your phone (or fully quit the Limitless app).
  2. Restart the Mac's Bluetooth service (it restarts on its own; other
     Bluetooth devices reconnect after a few seconds):
     ```bash
     sudo pkill bluetoothd
     ```
  3. Tap the Pendant to wake it, then run `python3 -m pendant.cli scan`.
  4. Run `sync` again.
- **Web page export seems stuck on "Working...":** exports now run as a
  separate process and the page shows live progress ("Transcribing recording
  3 of 12") plus a log box under the button. The first transcription ever
  downloads the speech model (~150 MB), which can take a few minutes - the
  log says so. If you see "Lost connection to the local server", the Terminal
  window running `gui` was closed or stopped: reopen it and reload the page.
  Clicking Export again while one is running just shows the running one's
  progress. If an export fails, the same thing can be run directly for the
  full error: `python3 -m pendant.cli transcribe 2026-11-16`.
- **Transcripts are cached:** each recording's transcript is saved next to
  its audio as `<name>.transcript.json`, so exporting the same day again is
  fast. It is redone automatically if the model size or language changes.
  Delete those files to force a full re-transcription. Near-empty recordings
  (under ~1 KB of audio) are skipped.
- **Transcribing a language other than English:** English is the default.
  Set `PENDANT_LANGUAGE` to a language code (`es`, `fr`, `de`, ...) or to
  `auto` to detect it per recording, e.g.
  `PENDANT_LANGUAGE=auto python3 -m pendant.cli transcribe 2026-11-16`
  (for the web page: `PENDANT_LANGUAGE=auto python3 -m pendant.cli gui`).
- **`transcribe` fails with an error mentioning `metadata_errors`:** this
  means `pip` installed a too-new version of the `av` package that the
  transcription library isn't compatible with yet (already pinned in
  `requirements.txt`, but if you installed before that fix landed):
  ```bash
  pip install -r requirements.txt
  ```
  (If `git pull` hasn't been run recently, do that first.) Then re-run
  whatever command failed.
- **"Device not found" during scan:** make sure the Pendant is powered on and
  awake (tap it), and isn't currently connected to your phone via the
  official Limitless app - only one device can hold the Bluetooth connection
  at a time.
- **`status`/`info` connects fine but times out with no response:** this
  showed up during testing and turned out to be unrelated to pairing - it
  was fixed by sending commands with GATT write acknowledgement enabled
  (already the default now). If it comes back, run
  `python3 -m pendant.cli explore` (fully read-only, sends no commands,
  just lists everything the device exposes) and send its log back.
- **Everything logs to `data/logs/`:** if anything goes wrong, the easiest
  way to report it is to attach the newest file(s) from that folder rather
  than copy-pasting Terminal output.
- **`opuslib` / decode errors:** confirm `brew install opus` was run - the
  Python `opuslib` package needs the system Opus library installed
  separately.
- **"command not found: python3"**: Python isn't installed or isn't on your
  PATH - revisit [2.1](#21-check-python).
- **Forgot to activate the virtual environment:** if you see
  `ModuleNotFoundError`, run `source .venv/bin/activate` again (must be done
  in every new Terminal window).
- **"unidentified developer" warning on `Sync Pendant.command`:**
  right-click it and choose **Open** instead of double-clicking, then
  confirm once - macOS only asks this the first time.

---

### Cloud upload problems

| What you see | What it means / what to do |
|---|---|
| `Cloud upload is not set up` | Run `python -m pendant.cli login`. |
| `the server rejected the API key` | The key is wrong or was revoked. Make a new one in the web app and run `login` again. |
| `gave up after 5 tries (network error ...)` | The server is unreachable (internet down, wrong address, server not running). Check the address in `data/rememo_config.json`, then run `upload` again. Nothing is lost. |
| `skipped ... no synced timestamp` | That recording has no real clock time, so it cannot be placed on a day. It stays local. |
| `upload --status` shows "Waiting to upload" never going down | Run `upload` and read the error line printed for each recording. |

## 10. FAQ

**Does this stop me from using the official Limitless app?**
No changes are made to pairing or the device's configuration, so the
official app should keep working exactly as before. If you notice any
interference, stop and report it immediately.

**Can this delete my recordings from the Pendant?**
No. There is no delete/erase/factory-reset code path anywhere in this tool
- it's a permanent design decision, not a setting you could accidentally
change.

**What if my recordings come back encrypted?**
Stop and don't run further `sync` commands - see
[Section 4](#4-downloading-recordings). Decrypting requires a real decision
about the device that needs to be made together, not something the tool
does automatically.

**Where does the transcription happen - is my audio sent anywhere?**
Transcription runs locally on your Mac (via a local speech-recognition
model). Nothing is uploaded to any cloud service by this tool. You choose
when and what to paste into ChatGPT yourself.

**Do I need to keep the Terminal window open all the time?**
No - only while a command is actively running. You can close Terminal
between syncs.

---

## 11. Getting help

If anything doesn't work as described above:
1. Find the newest file(s) in `data/logs/` from the command that had a problem
2. Send those log files, plus a short description of what you expected vs.
   what happened
3. A screen-share call can also help for anything hard to describe in text
