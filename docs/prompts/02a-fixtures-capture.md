# Prompt 02a: Capture real Pendant data as test fixtures (Mac tool)

Why: the developer has no Pendant. One real capture from the client lets us replay a real sync into the server and the mobile app, with real fragmenting and timing, without hardware.

Run in plan mode first. Needs no hardware to write and unit test. The client runs it once (docs/CLIENT_TEST_GUIDE.md, Test A).

```
Read CLAUDE.md (Section 4), pendant/ble_client.py, pendant/protocol.py, pendant/audio_store.py, pendant/cli.py and tests/.

Add a read-only capture feature to the existing Mac tool. It must not send any new command to the Pendant and must not change what sync sends.

1. New flag: pendant sync --capture. When set, every raw BLE notification received on the data characteristic during sync is appended to data/fixtures/<YYYYMMDD_HHMMSS>/notifications.jsonl, one JSON object per line: {"t_ms": <ms since sync start>, "hex": "<raw bytes as hex>"}. Also write data/fixtures/<same>/commands.jsonl listing the commands we sent (type and t_ms), and meta.json (tool version, firmware string, MTU, page count, python and bleak versions). No MAC address, no account data.
2. Also save the decoded outputs next to them: copy the recordings produced by this sync into data/fixtures/<same>/recordings/ and write expected.json (per recording: session, run, first_absolute_timestamp_ms, page count, byte length of opus data, sha256).
3. Make Sync Pendant.command and the web GUI sync button pass --capture only when an environment variable PENDANT_CAPTURE=1 is set, so normal use is unchanged.
4. A new module pendant/replay.py with a ReplayTransport that feeds a notifications.jsonl through the same notification handler the real client uses (honoring t_ms scaled by an optional speed factor), so protocol parsing and sync logic can be tested end to end without Bluetooth. Add pendant sync --replay <fixture dir> using it.
5. Tests: capture writes the expected files (use a fake transport), replay of a small synthetic fixture produces identical recordings to the live path, and a unit test that confirms no command type outside ALLOWED_COMMANDS is ever sent. Keep all existing tests passing.
6. README: a short section "Capturing a test fixture" with the exact commands, and a warning that fixtures contain real audio, so only use a scripted test recording.

Commit in small steps; do not push. Tell me exactly what to send the client.
```
