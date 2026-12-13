"""Command-line interface.

Usage:
    python -m pendant.cli scan
    python -m pendant.cli status
    python -m pendant.cli info
    python -m pendant.cli explore
    python -m pendant.cli sync [--max-minutes N] [--capture] [--replay <fixture dir> [--replay-speed N]]
    python -m pendant.cli login                       (set up cloud upload)
    python -m pendant.cli upload [--status]           (send saved recordings to the cloud)
    python -m pendant.cli decode <opus_file>
    python -m pendant.cli transcribe <YYYY-MM-DD> [--to <date>] [--format md|txt|json]
    python -m pendant.cli combine-audio <YYYY-MM-DD> [--to <date>]
    python -m pendant.cli gui
    python -m pendant.cli pack-fixture [--out DIR] [--reveal]
    python -m pendant.cli verify-backup [--no-decode]
    python -m pendant.cli free-storage [--offline]   (dry run only, changes nothing)

Commands that talk to the device need `scan` to have been run at least
once (it remembers the address automatically after that). `gui` opens a
browser-based interface covering sync + date-based export, for anyone who
prefers not to type commands.
"""

import asyncio
import sys

import click

from .ble_client import PendantClient, resolve_pendant_address, scan_for_pendants
from .ble_errors import friendly_ble_error
from . import config
from .config import get_pendant_address, save_pendant_address
from .logging_utils import SessionLog
from .sync_state import SyncState


@click.group()
def cli():
    """Local, cloud-independent tooling for the Limitless Pendant."""


@cli.command()
@click.option("--time", "-t", "duration", default=10.0, help="Scan duration in seconds")
def scan(duration):
    """Scan for nearby BLE devices and highlight likely Pendants."""
    with SessionLog("scan") as log:
        results = asyncio.run(scan_for_pendants(duration))

        pendants = [r for r in results if r.is_pendant]
        others = [r for r in results if not r.is_pendant]

        if pendants:
            log.echo("Pendant devices found:")
            for r in pendants:
                rssi = f" (RSSI {r.rssi})" if r.rssi is not None else ""
                log.echo(f"  {r.address}  {r.name or 'Unknown'}{rssi}  [{r.match_reason}]")
            save_pendant_address(pendants[0].address)
            log.echo("")
            log.echo(f"Saved as the address to use for other commands: {pendants[0].address}")
            log.echo("(You don't need to do anything else - this is remembered automatically.)")
        else:
            log.echo("No Pendant found in this scan.")
            log.echo(
                "Make sure it's powered on and awake (tap it), and that it isn't "
                "currently connected to a phone via the official Limitless app."
            )

        if others:
            log.echo("")
            log.echo(f"Other BLE devices seen ({len(others)}):")
            for r in others:
                rssi = f" (RSSI {r.rssi})" if r.rssi is not None else ""
                log.echo(f"  {r.address}  {r.name or 'Unknown'}{rssi}")


def _run_ble(coro):
    """asyncio.run() for commands that talk to the Pendant, translating known
    Bluetooth errors (e.g. stale pairing) into plain-English advice. Any
    other error is re-raised untouched."""
    try:
        return asyncio.run(coro)
    except click.ClickException:
        raise
    except Exception as exc:
        help_text = friendly_ble_error(exc)
        if help_text is None:
            raise
        raise click.ClickException(help_text) from exc


async def _connected_client(log) -> PendantClient:
    try:
        address = await resolve_pendant_address(log.echo)
    except RuntimeError as exc:
        raise click.ClickException(str(exc))
    client = PendantClient(address, log=log.echo)
    connected = await client.connect()
    if not connected:
        raise click.ClickException("Could not connect - see log above for details.")
    return client


async def _best_effort_sync_time(client: PendantClient, log) -> None:
    """Try to sync the clock before other commands, matching the documented
    flow (see PROTOCOL.md). Never fatal - if it times out we still attempt
    the real command afterwards, since we don't know for certain the device
    requires this first."""
    try:
        await client.sync_time()
        log.echo("Clock synced.")
    except asyncio.TimeoutError:
        log.echo("[warn] clock sync got no response within the timeout - trying the actual command anyway.")


def _no_response_help(log) -> None:
    log.echo("")
    log.echo("No response from the device within the timeout. This usually means one of:")
    log.echo("  - it went back to sleep - tap it to wake it, then re-run")
    log.echo("  - it's currently connected to your phone via the official Limitless app")
    log.echo("    (only one device can hold its BLE connection at a time)")
    log.echo("Please send this log file back either way - the debug lines above show exactly")
    log.echo("what was sent and whether anything came back at all.")


@cli.command()
def status():
    """Read device status: recording state, storage %, battery."""
    with SessionLog("status") as log:
        async def run():
            client = await _connected_client(log)
            try:
                log.echo("")
                await _best_effort_sync_time(client, log)
                try:
                    status = await client.get_status()
                except asyncio.TimeoutError:
                    _no_response_help(log)
                    raise click.ClickException("Device did not respond to a status request.")
                log.echo("")
                log.echo(f"Recording: {status.get('is_recording')}")
                log.echo(f"Storage used: {status.get('storage_used_percent')}%")
                pages = status.get("storage_pages")
                if pages:
                    log.echo(
                        f"Storage pages: total {pages['total']}, free {pages['free']}, "
                        f"oldest {pages['oldest']}, newest {pages['newest']}, "
                        f"session {pages['session']}"
                    )
                log.echo(f"Wifi connected: {status.get('wifi_connected')}")
                battery = status.get("battery")
                if battery:
                    log.echo(f"Battery: {battery.get('level')}% (charging={battery.get('charging')})")
            finally:
                await client.disconnect()

        _run_ble(run())


@cli.command()
def info():
    """Read device info: firmware version and MAC address.

    Only these two fields are currently decoded - this response message's
    full layout on real hardware doesn't match pendant-cli's documented
    schema, see proto/pendant.proto's DeviceInfoMsg comment. Run `explore`
    if you need more than this."""
    with SessionLog("info") as log:
        async def run():
            client = await _connected_client(log)
            try:
                log.echo("")
                await _best_effort_sync_time(client, log)
                try:
                    info = await client.get_info()
                except asyncio.TimeoutError:
                    _no_response_help(log)
                    raise click.ClickException("Device did not respond to an info request.")
                log.echo("")
                log.echo(f"Firmware: {info.get('firmware_version')}")
                log.echo(f"MAC address: {info.get('mac_address')}")
            finally:
                await client.disconnect()

        _run_ble(run())


@cli.command()
def explore():
    """List every GATT service/characteristic on the device (read-only,
    diagnostic only - sends no protocol commands)."""
    with SessionLog("explore") as log:
        async def run():
            client = await _connected_client(log)
            try:
                log.echo("")
                await client.explore_services()
            finally:
                await client.disconnect()

        _run_ble(run())


def _print_sync_result(log, result) -> None:
    if result.pages_received == 0:
        _no_response_help(log)

    log.echo("")
    log.echo(f"Pages received: {result.pages_received}")
    log.echo(f"  new: {result.pages_new}  already downloaded: {result.pages_already_seen}")
    if result.pages_received:
        log.echo(
            f"  device page index {result.index_min}..{result.index_max}, "
            f"sessions {result.session_min}..{result.session_max}"
        )
    log.echo(f"  download stopped because: {result.stop_reason}")
    if result.stop_reason.startswith("hit the overall"):
        log.echo(
            "  [!] NOT everything was downloaded. The device always restarts from its oldest "
            "page, so run sync again with a longer limit, e.g. --max-minutes 240."
        )
    log.echo(f"Recordings saved: {len(result.recordings_saved)}")
    for saved in result.recordings_saved:
        log.echo(
            f"  session {saved['session']} run {saved['run']}: "
            f"{saved['page_count']} pages -> {saved['opus_path'] or '(no plaintext audio)'}"
        )
        if saved["is_encrypted"]:
            log.echo(
                "    [!] this recording's audio is ENCRYPTED. Decrypting it requires "
                "injecting a new key onto the device (a 'rekey'), which the project's "
                "safety rules say NOT to do without discussing it with you first - "
                "see CLAUDE.md Section 7.4 / Section 9. No audio was saved for it."
            )

    if result.any_encrypted:
        log.echo("")
        log.echo(
            "SUMMARY: at least one recording on this device is encrypted. "
            "This is the key open question from the project plan (Section 7.4) - "
            "please share this log so we can decide how to proceed."
        )


def _replay_sync(log, fixture_dir: str, speed: float) -> None:
    """sync --replay: run the real sync code against a captured fixture. No
    Bluetooth, no Pendant. Output goes to data/replay_output/, never into the
    real recordings folder or the real sync state."""
    import json
    import shutil
    from pathlib import Path

    from .capture import assemble_recordings, compare_with_expected, summarize_recordings
    from .config import REPLAY_OUTPUT_DIR
    from .replay import ReplayTransport

    fixture = Path(fixture_dir)
    if not (fixture / "notifications.jsonl").exists():
        raise click.ClickException(f"{fixture} has no notifications.jsonl - is it a fixture folder?")

    out = REPLAY_OUTPUT_DIR / fixture.resolve().name
    if out.exists():
        shutil.rmtree(out)  # our own previous replay output, nothing else
    out.mkdir(parents=True)

    async def run():
        client = PendantClient("replay", log=log.echo)
        # Replays have no 30 s of silence to wait out at the end.
        client.download_idle_timeout = 2.0
        client.download_first_page_timeout = 10.0
        await client.attach_transport(ReplayTransport.from_fixture(fixture, speed))
        try:
            log.echo(f"Replaying {fixture} (speed {speed if speed > 0 else 'instant'}) - no Bluetooth involved.")
            await _best_effort_sync_time(client, log)
            result = await client.sync_recordings(
                SyncState(path=out / "sync_state.json"), recordings_dir=out / "recordings"
            )
        finally:
            await client.disconnect()
        return client, result

    client, result = asyncio.run(run())
    _print_sync_result(log, result)

    expected_path = fixture / "expected.json"
    if expected_path.exists():
        recordings, counts = assemble_recordings(client._download_pages)
        diffs = compare_with_expected(
            summarize_recordings(recordings, counts), json.loads(expected_path.read_text())
        )
        log.echo("")
        if diffs:
            log.echo("REPLAY RESULT: MISMATCH with expected.json:")
            for d in diffs:
                log.echo(f"  - {d}")
            raise click.ClickException("Replay did not reproduce expected.json")
        log.echo("REPLAY RESULT: MATCHES expected.json")
    log.echo(f"Replay output: {out}")


@cli.command()
@click.option(
    "--capture",
    is_flag=True,
    envvar="PENDANT_CAPTURE",
    help="Also save the raw Bluetooth traffic to data/fixtures/ for use as a test fixture "
    "(listening only; sends nothing extra). Also switched on by PENDANT_CAPTURE=1.",
)
@click.option(
    "--replay",
    "replay_dir",
    type=click.Path(exists=True, file_okay=False),
    help="Run the sync logic against a captured fixture folder instead of a real Pendant.",
)
@click.option("--replay-speed", default=20.0, show_default=True, help="Replay speed factor (0 = instant).")
@click.option(
    "--max-minutes",
    type=float,
    default=None,
    help="Longest a download may take (default 240). A full device takes about 95 minutes.",
)
@click.option(
    "--no-upload",
    is_flag=True,
    help="Do not upload to the cloud after downloading (upload only runs if `login` was done).",
)
def sync(capture, replay_dir, replay_speed, max_minutes, no_upload):
    """Download all NEW recordings from the device and save them locally,
    organized by date. Never deletes anything from the device."""
    if replay_dir and capture:
        raise click.UsageError("--capture and --replay cannot be combined")

    with SessionLog("sync") as log:
        if replay_dir:
            _replay_sync(log, replay_dir, replay_speed)
            return

        async def run():
            client = await _connected_client(log)
            recorder = None
            try:
                log.echo("")
                sync_state = SyncState()
                if capture:
                    from .capture import start_capture

                    recorder = start_capture(client, sync_state, log.echo)
                await _best_effort_sync_time(client, log)

                result = await client.sync_recordings(sync_state, max_minutes=max_minutes)
                _print_sync_result(log, result)
            finally:
                if recorder is not None:
                    recorder.close_quietly()
                await client.disconnect()

        _run_ble(run())

        if not no_upload:
            from .uploader import safe_upload_after_sync

            safe_upload_after_sync(log.echo)


@cli.command()
@click.option("--url", prompt="Rememo server address (e.g. https://api.example.com)")
@click.option("--key", prompt="API key (starts with rm_)", hide_input=True)
def login(url, key):
    """Save the cloud server address and API key used by `upload` and `sync`."""
    from .uploader import UploadConfig, UploadError, _call_json, load_config, save_config

    cfg = UploadConfig(api_url=url.strip().rstrip("/"), api_key=key.strip())
    try:
        _call_json(cfg, "GET", "/v1/lifelogs?limit=1", sleep=lambda s: None)
    except UploadError as exc:
        raise click.ClickException(f"Could not log in: {exc}")
    previous = load_config()
    save_config(cfg.api_url, cfg.api_key, previous.since if previous else None)
    click.echo("Logged in. Saved to data/rememo_config.json (never committed).")
    click.echo("From now on `sync` uploads new recordings automatically.")


@cli.command()
@click.option("--status", "show_status", is_flag=True, help="Show upload counts and exit.")
@click.option("--since", default=None, help="Only upload recordings from this day on (YYYY-MM-DD).")
@click.option("--save-since", is_flag=True,
              help="Remember --since so `sync` also only uploads from that day on.")
@click.option("--limit", type=int, default=None,
              help="Upload at most N recordings (newest first). For small test runs.")
@click.option("--only", default=None,
              help="Upload only recordings whose path contains this text, e.g. 105439_s123r1.")
def upload(show_status, since, save_since, limit, only):
    """Upload saved recordings that are not on the cloud server yet. Safe to re-run."""
    from . import uploader

    if show_status:
        click.echo("\n".join(uploader.status_lines()))
        return
    cfg = uploader.load_config()
    if cfg is None:
        raise click.ClickException("Cloud upload is not set up. Run: python -m pendant.cli login")
    if since:
        import datetime

        try:
            datetime.date.fromisoformat(since)
        except ValueError:
            raise click.ClickException("--since must look like 2026-12-09")
        if save_since:
            uploader.save_config(cfg.api_url, cfg.api_key, since)
            click.echo(f"Saved: uploads will only include recordings from {since} on.")
    result = uploader.upload_pending(cfg, click.echo, since=since, limit=limit, only=only)
    click.echo(f"Cloud upload: {result.summary()}")
    for key, why in result.skipped:
        click.echo(f"  skipped {key}: {why}")
    if result.failed:
        raise click.ClickException("Some uploads failed. Re-run `upload` to retry.")


@cli.command("pack-fixture")
@click.option("--out", "out_dir", type=click.Path(file_okay=False), help="Where to put the zip (default: Desktop).")
@click.option("--reveal", is_flag=True, help="Show the zip in Finder when done (macOS).")
@click.option("--allow-unfiltered", is_flag=True, hidden=True)
def pack_fixture(out_dir, reveal, allow_unfiltered):
    """Zip the newest `sync --capture` fixture plus the newest 3 logs into one
    file to send back. Refuses captures that are unfiltered or empty."""
    import subprocess
    from pathlib import Path

    from .fixture_pack import PackError, pack

    target = Path(out_dir) if out_dir else Path.home() / "Desktop"
    if not target.exists() and not out_dir:
        target = Path.home()
    try:
        zip_path = pack(target, allow_unfiltered=allow_unfiltered)
    except PackError as exc:
        raise click.ClickException(str(exc))
    click.echo(f"Packed: {zip_path}  ({zip_path.stat().st_size / 1_000_000:.1f} MB)")
    if reveal:
        try:
            subprocess.run(["open", "-R", str(zip_path)], check=False)
        except OSError:
            pass


@cli.command()
@click.argument("input_file", type=click.Path(exists=True))
@click.argument("output_file", required=False)
def decode(input_file, output_file):
    """Decode a raw .opus recording to a playable .wav file."""
    from .opus_decoder import decode_opus_file

    if output_file is None:
        output_file = input_file.rsplit(".", 1)[0] + ".wav"

    stats = decode_opus_file(input_file, output_file)
    click.echo(f"Decoded {stats.frame_count} frames, {stats.duration_sec:.1f}s -> {output_file}")


@cli.command("verify-backup")
@click.option(
    "--decode/--no-decode",
    default=True,
    show_default=True,
    help="Also decode each saved recording to prove it contains real audio (needs libopus).",
)
def verify_backup_cmd(decode):
    """Check that every downloaded page is safely saved on this computer.

    Read-only: talks to no device, changes nothing, deletes nothing. Exit
    status is 1 if the backup is not proven complete."""
    from .backup_check import verify_backup

    report = verify_backup(decode=decode, log=click.echo)
    click.echo("")
    for line in report.summary_lines():
        click.echo(line)
    if not report.ok:
        sys.exit(1)


@cli.command("free-storage")
@click.option(
    "--offline",
    is_flag=True,
    help="Do not connect to the Pendant; plan from the saved page map only.",
)
@click.option("--decode/--no-decode", default=False, show_default=True,
              help="Also decode every saved recording first (slower).")
@click.option(
    "--delete",
    "delete_count",
    type=str,
    default=None,
    help="DESTRUCTIVE: permanently delete this many of the Pendant's OLDEST pages, or "
    "'all' for every page already backed up. Asks you to type ERASE first.",
)
def free_storage_cmd(offline, decode, delete_count):
    """Show which Pendant pages are provably safe on this computer (dry run),
    or with --delete N free space by deleting the oldest pages.

    Without --delete this only reads. With --delete it refuses unless every
    page on the Pendant is already backed up and verified here."""
    from .backup_check import verify_backup
    from .free_storage import plan_free_storage
    from .page_index import PageIndexMap

    if delete_count is not None:
        if delete_count.strip().lower() == "all":
            delete_count = "all"
        elif delete_count.isdigit() and int(delete_count) >= 1:
            delete_count = int(delete_count)
        else:
            raise click.UsageError("--delete takes a whole number (1 or more) or the word all")
    if delete_count is not None and offline:
        raise click.UsageError("--delete needs the Pendant, so it cannot be used with --offline")

    # Deleting always re-proves the backup, including decoding every file.
    report = verify_backup(decode=True if delete_count else decode, log=click.echo)
    state = SyncState()
    page_map = PageIndexMap(config.SYNC_STATE_PATH.with_name("page_index.json"))

    if delete_count is None:
        device_pages = None
        if not offline:
            with SessionLog("free_storage") as log:
                async def run():
                    client = await _connected_client(log)
                    try:
                        await _best_effort_sync_time(client, log)
                        return (await client.get_status()).get("storage_pages")
                    finally:
                        await client.disconnect()

                device_pages = _run_ble(run())

        plan = plan_free_storage(report, state, page_map, device_pages)
        click.echo("")
        for line in plan.summary_lines():
            click.echo(line)
        return

    from .erase_pages import MAX_BATCH, delete_oldest_pages, empty_page_count
    from .protocol import ERASE_CONFIRMATION

    if delete_count != "all" and delete_count > MAX_BATCH:
        raise click.UsageError(f"--delete is limited to {MAX_BATCH} pages per run")

    click.echo("")
    for line in report.summary_lines():
        click.echo(line)
    empties = empty_page_count(report)
    if empties:
        click.echo(f"({empties} downloaded pages hold no audio at all; they may be deleted too.)")
    click.echo("")
    what = (
        f"every page already backed up here (up to {len(state)})" if delete_count == "all" else f"{delete_count} page(s)"
    )
    click.echo(f"This will PERMANENTLY delete {what} from the Pendant. This cannot be undone.")
    typed = click.prompt(f"Type {ERASE_CONFIRMATION} to continue, anything else cancels", default="", show_default=False)
    if typed.strip() != ERASE_CONFIRMATION:
        raise click.ClickException("Cancelled. Nothing was deleted.")

    with SessionLog("free_storage_delete") as log:
        async def run():
            client = await _connected_client(log)
            try:
                await _best_effort_sync_time(client, log)
                return await delete_oldest_pages(
                    client,
                    None if delete_count == "all" else delete_count,
                    report=report,
                    sync_state=state,
                    proof_path=config.DATA_DIR / "erase_proof.json",
                    log=log.echo,
                )
            finally:
                await client.disconnect()

        result = _run_ble(run())

    log_line = click.echo
    log_line("")
    if result.problems:
        log_line("NOT DELETED. Reasons:")
        for problem in result.problems:
            log_line(f"  - {problem}")
        sys.exit(1)
    if result.stopped_reason:
        log_line(f"STOPPED after {result.deleted} page(s): {result.stopped_reason}")
        sys.exit(1)
    before, after = result.before, result.after or result.before
    log_line(f"Deleted {result.deleted} page(s).")
    log_line(f"  free pages: {before['free']} -> {after['free']}")
    log_line(f"  oldest: {before['oldest']} -> {after['oldest']}, newest: {before['newest']} -> {after['newest']}")
    new_pages = after['newest'] - before['newest']
    if new_pages > 0:
        log_line(
            f"  The Pendant recorded {new_pages} NEW page(s) into the freed space meanwhile. "
            f"That is normal: it is recording again. Run Sync later to back them up."
        )


@cli.command("combine-audio")
@click.argument("date", metavar="YYYY-MM-DD")
@click.option(
    "--to", "end_date", metavar="YYYY-MM-DD", default=None,
    help="End date (inclusive) for a range. Omit to combine just one day."
)
def combine_audio(date, end_date):
    """Combine a day's (or a date range's) recordings into one playable WAV
    file, in order, with a short gap between clips - for listening back to
    a stretch of time directly, not just reading the transcript."""
    from .audio_export import combine_audio_range

    out_path = combine_audio_range(date, end_date or date)
    click.echo(f"Wrote {out_path}")


@cli.command()
@click.argument("date", metavar="YYYY-MM-DD")
@click.option(
    "--to", "end_date", metavar="YYYY-MM-DD", default=None,
    help="End date (inclusive) for a range - combines every day from DATE to --to "
    "into one transcript, e.g. a full week or month."
)
@click.option(
    "--format", "output_format", type=click.Choice(["md", "txt", "json"]), default="md"
)
def transcribe(date, end_date, output_format):
    """Transcribe recordings into one clean transcript file.

    Give just a date for a single day, or add --to for a date range."""
    def progress(message: str) -> None:
        click.echo(message)

    if end_date:
        from .transcript_export import export_transcript_range

        out_path = export_transcript_range(
            date, end_date, output_format=output_format, progress=progress
        )
    else:
        from .transcript_export import export_daily_transcript

        out_path = export_daily_transcript(date, output_format=output_format, progress=progress)
    click.echo(f"Wrote {out_path}")


@cli.command()
@click.option("--port", default=5151, help="Local port to serve on.")
def gui(port):
    """Open a local web page for syncing and exporting by date - no CLI
    commands needed. Only reachable from this Mac (127.0.0.1), nothing is
    uploaded anywhere."""
    import threading
    import webbrowser

    from .webapp import run as run_webapp

    url = f"http://127.0.0.1:{port}"
    click.echo(f"Opening {url} - close this window to stop the server.")
    threading.Timer(1.0, lambda: webbrowser.open(url)).start()
    run_webapp(port=port)


def main():
    cli()


if __name__ == "__main__":
    sys.exit(main())
