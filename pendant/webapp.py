"""Local web interface: browse recorded dates, sync, and export a
transcript or combined audio by picking dates - no CLI commands to type.

Runs only on 127.0.0.1 (localhost) - never reachable from the network, no
accounts, nothing uploaded anywhere. It's a friendlier front end over the
exact same safe, already-audited functions the CLI uses (pendant/ble_client.py,
pendant/transcript_export.py, pendant/audio_export.py) - this file adds no
new way to talk to the Pendant, it only calls the existing sync_recordings(),
which is itself restricted to protocol.ALLOWED_COMMANDS.

Exports run the real CLI commands (`transcribe`, `combine-audio`) in a
separate process rather than in a thread of this server - see pendant/jobs.py.
"""

import asyncio
import time
from pathlib import Path

from flask import Flask, jsonify, request, send_file

from .ble_errors import friendly_ble_error
from .config import RECORDINGS_DIR, get_pendant_address
from .jobs import Job, cli_command, get_job, start_job, start_process_job

app = Flask(__name__)


def _available_dates() -> list[str]:
    if not RECORDINGS_DIR.exists():
        return []
    return sorted((p.name for p in RECORDINGS_DIR.iterdir() if p.is_dir()), reverse=True)


def _start_cli_job(key: str, params: dict, *cli_args: str):
    """Run a CLI command (transcribe / combine-audio) as a separate process.
    A function of its own so tests can swap in an in-process runner."""
    return start_process_job(cli_command(*cli_args), key=key, params=params)


def _job_response(job_id: str, started_new: bool):
    """Response for starting a job. If a job of the same kind was already
    running we hand back that job (and what it's doing) instead of a new one."""
    body = {"job_id": job_id, "already_running": not started_new}
    if not started_new:
        existing = get_job(job_id)
        body["params"] = existing.params if existing is not None else None
    return jsonify(body)


PAGE = """<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>Rememo Pendant</title>
<style>
  :root { --accent: #0f766e; --accent-dark: #0a5a54; --glow: #14a89c; --ink: #15171a; --muted: #5b6068; --line: #e4e4de; --bg: #f6f6f3; }
  * { box-sizing: border-box; }
  body { font-family: Inter, -apple-system, "Segoe UI", sans-serif; max-width: 760px; margin: 0 auto; padding: 1.5rem 1rem 4rem; color: var(--ink);
         background: radial-gradient(900px 420px at 85% -10%, rgba(20,168,156,.10), transparent 60%), var(--bg); line-height: 1.45; }
  .brand { display: flex; align-items: center; gap: .75rem; margin-bottom: 1.25rem; }
  .logo { width: 44px; height: 44px; border-radius: 12px; background: linear-gradient(135deg, var(--glow), var(--accent-dark)); display: flex; align-items: center; justify-content: center; gap: 3px; box-shadow: 0 6px 16px -4px rgba(15,118,110,.5); }
  .logo i { display: block; width: 3px; border-radius: 2px; background: #fff; }
  h1 { font-size: 1.5rem; margin: 0; letter-spacing: -0.02em; }
  .tag { font-size: .85rem; color: var(--muted); margin: 0; }
  h2 { font-size: 1rem; margin: 0 0 .5rem; letter-spacing: -0.01em; }
  p { margin: .4rem 0; }
  button { background: linear-gradient(180deg, var(--glow), var(--accent)); color: #fff; border: none; padding: .65rem 1.2rem; min-height: 42px; border-radius: 10px; cursor: pointer; font-size: .92rem; font-weight: 600; font-family: inherit;
           box-shadow: 0 2px 6px -1px rgba(15,118,110,.35); transition: filter .15s, transform .05s; }
  button:hover { filter: brightness(1.08); }
  button:active { transform: translateY(1px); }
  button:disabled { background: #b9bfc0; box-shadow: none; cursor: default; }
  input[type=date], input[type=text], input[type=number], input[type=password], select { padding: .55rem .7rem; min-height: 40px; border-radius: 10px; border: 1px solid var(--line); background: #fff; font: inherit; }
  input:focus, select:focus { outline: 2px solid var(--accent); outline-offset: 1px; }
  .row { display: flex; gap: .75rem; align-items: center; margin: .75rem 0; flex-wrap: wrap; }
  .card { background: #fff; border: 1px solid var(--line); border-radius: 16px; padding: 1.15rem 1.35rem; margin-top: 1rem;
          box-shadow: 0 1px 2px rgba(21,23,26,.04), 0 4px 16px -6px rgba(21,23,26,.08); }
  .status { font-size: .9rem; color: var(--muted); white-space: pre-wrap; }
  .log { display: none; font-family: ui-monospace, Menlo, monospace; font-size: .74rem; color: #3b4047; background: var(--bg); border: 1px solid var(--line); border-radius: 10px; padding: .6rem; max-height: 10rem; overflow: auto; white-space: pre-wrap; }
  .ok { color: #0f766e; }
  .err { color: #b3261e; }
  a { color: var(--accent); }
  a.download { display: inline-block; margin-top: .5rem; font-weight: 600; }
  .dates { font-size: .85rem; color: var(--muted); }
  #glanceCard { border-color: rgba(15,118,110,.25); background: linear-gradient(180deg, #fff, #f1f8f7); }
  #liveCard { border-color: rgba(20,168,156,.5); }
</style>
</head>
<body>
<div class="brand">
  <div class="logo" aria-hidden="true"><i style="height:10px"></i><i style="height:20px"></i><i style="height:26px"></i><i style="height:16px"></i><i style="height:22px"></i></div>
  <div><h1>Rememo Pendant</h1><p class="tag">Keeps your Pendant synced, backed up and free.</p></div>
</div>

<div class="card" id="glanceCard">
  <h2>At a glance</h2>
  <div id="glance" class="status">Loading...</div>
</div>

<div class="card" id="liveCard" style="display:none">
  <h2>Working right now</h2>
  <div id="liveText" class="status"></div>
  <pre id="liveLog" class="log" style="display:block"></pre>
</div>

<div class="card">
  <h2>Pendant</h2>
  <p>Check that the Pendant is connected and see its battery and storage. Reading only, nothing is changed.</p>
  <div class="row">
    <button id="pstatusBtn" onclick="runPendantStatus()">Check connection</button>
    <button id="pscanBtn" onclick="runPendantScan()">Find nearby Pendants</button>
  </div>
  <div id="pendantStatus" class="status"></div>
  <p class="dates">Using a second Pendant needs its own separate data folder so the two never get mixed up.
  Ask the developer to set that up; it is not switched from this page.</p>
</div>

<div class="card">
  <h2>Sync</h2>
  <p>Downloads any new recordings from the Pendant. Never deletes anything from the device.</p>
  <div class="row">
    <button id="syncBtn" onclick="runSync()">Sync Pendant</button>
    <label><input type="checkbox" id="cloudUpload" checked> Cloud upload</label>
  </div>
  <div id="syncStatus" class="status"></div>
  <pre id="syncLog" class="log"></pre>
</div>

<div class="card">
  <h2>Automatic mode</h2>
  <p>Keeps the Pendant synced by itself while this window is open (keep the Pendant near the Mac).</p>
  <div class="row">
    <label><input type="checkbox" id="autoSync"> Sync and upload automatically every</label>
    <input type="text" id="autoInterval" size="4" value="30"> minutes
  </div>
  <div class="row">
    <label><input type="checkbox" id="autoDelete"> Also delete old Pendant recordings after they are safely backed up</label>
    <label>Type ERASE to turn this on <input type="text" id="autoConfirm" size="8" autocomplete="off"></label>
  </div>
  <p class="dates">Automatic deleting is OFF unless you turn it on. It only runs after a clean sync with nothing waiting
  to upload, deletes only OLD recordings (never anything recorded today), and only ones that this computer verified AND the
  cloud server confirmed it holds. If anything is in doubt it deletes nothing.</p>
  <div class="row"><button onclick="saveAuto()">Save</button></div>
  <div id="autoStatus" class="status"></div>
</div>

<div class="card">
  <h2>Phone setup</h2>
  <p>Open the Rememo phone app and type the server address below, then sign in with the same email and password you use on the Rememo web page. The phone must be on the same Wi-Fi as this Mac.</p>
  <div id="phoneInfo" class="status">Checking...</div>
</div>

<div class="card">
  <h2>Cloud upload</h2>
  <p>Saved recordings are sent to your Rememo account. Set it up once with
  <code>python -m pendant.cli login</code>.</p>
  <div id="uploadInfo" class="status">Checking...</div>
  <div class="row"><button id="uploadBtn" onclick="runUpload()">Upload now</button></div>
  <div id="uploadStatus" class="status"></div>
  <pre id="uploadLog" class="log"></pre>
</div>

<div class="card">
  <h2>Pendant storage</h2>
  <p>Sync only <b>copies</b> recordings to this computer. It never deletes anything from the Pendant,
  so the Pendant's storage does not free up by itself. First, check that your copy is complete:</p>
  <button id="backupBtn" onclick="runBackupCheck()">Check my backup</button>
  <div id="backupStatus" class="status"></div>
  <pre id="backupLog" class="log"></pre>
  <h3>Free Pendant storage</h3>
  <p class="dates">Permanently deletes the OLDEST recordings from the Pendant, only ones this computer has
  already saved and verified. It cannot be undone. Start with 1 page; after that works you can use a bigger number or <b>all</b>.</p>
  <div class="row">
    <label>Pages <input type="text" id="freeCount" value="1" size="6"></label>
    <label>Type ERASE <input type="text" id="freeConfirm" size="8" autocomplete="off"></label>
    <button id="freeBtn" onclick="runFree()">Free Pendant storage</button>
  </div>
  <div id="freeStatus" class="status"></div>
  <pre id="freeLog" class="log"></pre>
</div>

<div class="card">
  <h2>Export transcript</h2>
  <p>Pick a date, or a date range for a whole week/month combined.</p>
  <div class="row">
    <label>From <input type="date" id="t_start"></label>
    <label>To (optional) <input type="date" id="t_end"></label>
    <select id="t_format">
      <option value="md">Markdown (.md)</option>
      <option value="txt">Plain text (.txt)</option>
      <option value="json">JSON (.json)</option>
    </select>
    <button id="transcriptBtn" onclick="runExport('transcript')">Export</button>
  </div>
  <div id="transcriptStatus" class="status"></div>
  <pre id="transcriptLog" class="log"></pre>
</div>

<div class="card">
  <h2>Export combined audio</h2>
  <p>Joins that day's (or range's) recordings into one playable file.</p>
  <div class="row">
    <label>From <input type="date" id="a_start"></label>
    <label>To (optional) <input type="date" id="a_end"></label>
    <button id="audioBtn" onclick="runExport('audio')">Export</button>
  </div>
  <div id="audioStatus" class="status"></div>
  <pre id="audioLog" class="log"></pre>
</div>

<div class="card">
  <h2>Recordings available</h2>
  <div class="dates">{{ dates_text }}</div>
</div>

<script>
const LOST = 'Lost connection to the local server. Check that the Terminal window running the app is still open, then reload this page.';

function getJson(url, options) {
  return fetch(url, options).then(r => r.json());
}

function showLog(logEl, lines) {
  if (!logEl) return;
  logEl.textContent = (lines || []).join('\\n');
  logEl.style.display = lines && lines.length ? 'block' : 'none';
  logEl.scrollTop = logEl.scrollHeight;
}

function refreshLive() {
  getJson('/activity').then(d => {
    const card = document.getElementById('liveCard');
    if (!d.running.length) { card.style.display = 'none'; return; }
    card.style.display = 'block';
    document.getElementById('liveText').textContent = d.running.map(j => j.title).join(' + ') + ' (this can take a while; you can leave this window open)';
    const el = document.getElementById('liveLog');
    el.textContent = d.running.map(j => j.lines.join('\\n')).join('\\n');
    el.scrollTop = el.scrollHeight;
  }).catch(() => {});
}
function refreshGlance() {
  getJson('/overview').then(d => {
    const lines = [];
    if (d.storage) {
      const pct = Math.round(100 * d.storage.free / d.storage.total);
      const when = new Date(d.storage.time * 1000).toLocaleString();
      lines.push('Pendant storage: ' + pct + '% free (last seen ' + when + ')');
    } else {
      lines.push('Pendant storage: not read yet. Press Check connection when nothing is running.');
    }
    lines.push(d.auto_on ? 'Automatic mode is ON. It syncs, uploads and frees space by itself.' : 'Automatic mode is OFF.');
    lines.push('Last automatic result: ' + d.message);
    if (d.auto_on && d.next_run_in_min !== null) lines.push('Next automatic run in about ' + d.next_run_in_min + ' min.');
    document.getElementById('glance').textContent = lines.join('\\n');
  }).catch(() => {});
}
setInterval(refreshGlance, 5000);
refreshGlance();
setInterval(refreshLive, 2000);
refreshLive();

function lastProgress(lines) {
  // Newest line that isn't an indented stack-trace line.
  for (let i = (lines || []).length - 1; i >= 0; i--) {
    if (!/^\\s/.test(lines[i])) return lines[i];
  }
  return '';
}

function poll(jobId, statusEl, logEl, onDone, onFail, note) {
  getJson('/jobs/' + jobId).then(data => {
    showLog(logEl, data.log);
    if (data.status === 'running') {
      statusEl.className = 'status';
      statusEl.textContent = (note ? note + '\\n' : '') + 'Working... ' + lastProgress(data.log);
      setTimeout(() => poll(jobId, statusEl, logEl, onDone, onFail, note), 1000);
    } else if (data.status === 'done') {
      onDone(statusEl, data.result, jobId);
    } else {
      statusEl.className = 'status err';
      statusEl.textContent = 'Failed: ' + data.error;
      onFail();
    }
  }).catch(() => {
    statusEl.className = 'status err';
    statusEl.textContent = LOST;
    onFail();
  });
}

function describe(p) {
  if (!p || !p.start_date) return 'another request';
  return p.start_date + (p.end_date && p.end_date !== p.start_date ? ' to ' + p.end_date : '');
}

function runSync() {
  const btn = document.getElementById('syncBtn');
  const statusEl = document.getElementById('syncStatus');
  const logEl = document.getElementById('syncLog');
  btn.disabled = true;
  statusEl.className = 'status';
  statusEl.textContent = 'Connecting...';
  const enable = () => { btn.disabled = false; };
  const body = new URLSearchParams({ upload: document.getElementById('cloudUpload').checked ? '1' : '0' });
  getJson('/sync', { method: 'POST', body }).then(data => {
    poll(data.job_id, statusEl, logEl, (el, result) => {
      enable();
      refreshUploadInfo();
      el.className = 'status ok';
      el.textContent = 'Done. Pages: ' + result.pages_received + ' (' + result.pages_new + ' new). Recordings saved: ' + result.recordings_saved +
        (result.upload ? '\\nCloud upload: ' + result.upload : '') +
        (result.any_encrypted ? '\\n[!] Some recordings are encrypted - see the developer before doing anything else.' : '');
    }, enable);
  }).catch(() => { enable(); statusEl.className = 'status err'; statusEl.textContent = LOST; });
}

function refreshUploadInfo() {
  getJson('/upload/status').then(d => {
    const el = document.getElementById('uploadInfo');
    el.className = 'status';
    el.textContent = d.lines.join('\\n');
    document.getElementById('uploadBtn').disabled = !d.configured;
    if (!d.configured) document.getElementById('cloudUpload').checked = false;
  }).catch(() => {});
}

function runUpload() {
  const btn = document.getElementById('uploadBtn');
  const statusEl = document.getElementById('uploadStatus');
  const logEl = document.getElementById('uploadLog');
  btn.disabled = true;
  showLog(logEl, []);
  statusEl.className = 'status';
  statusEl.textContent = 'Uploading...';
  const enable = () => { btn.disabled = false; refreshUploadInfo(); };
  getJson('/upload', { method: 'POST' }).then(data => {
    poll(data.job_id, statusEl, logEl, (el, result) => {
      enable();
      el.className = result.failed ? 'status err' : 'status ok';
      el.textContent = 'Cloud upload: ' + result.summary;
    }, enable);
  }).catch(() => { enable(); statusEl.className = 'status err'; statusEl.textContent = LOST; });
}
refreshUploadInfo();

function runBackupCheck() {
  const btn = document.getElementById('backupBtn');
  const statusEl = document.getElementById('backupStatus');
  const logEl = document.getElementById('backupLog');
  btn.disabled = true;
  showLog(logEl, []);
  statusEl.className = 'status';
  statusEl.textContent = 'Checking...';
  const enable = () => { btn.disabled = false; };
  getJson('/backup/check', { method: 'POST' }).then(data => {
    poll(data.job_id, statusEl, logEl, (el, result) => {
      enable();
      el.className = result.ok ? 'status ok' : 'status err';
      el.textContent = result.lines.join('\\n');
    }, enable);
  }).catch(() => { enable(); statusEl.className = 'status err'; statusEl.textContent = LOST; });
}

function pendantJob(url, btnId, onDone) {
  const btn = document.getElementById(btnId);
  const el = document.getElementById('pendantStatus');
  btn.disabled = true;
  el.className = 'status';
  el.textContent = 'Working...';
  const enable = () => { btn.disabled = false; };
  getJson(url, { method: 'POST' }).then(data => {
    if (data.error) { enable(); el.className = 'status err'; el.textContent = data.error; return; }
    poll(data.job_id, el, null, (e, r) => { enable(); onDone(e, r); }, enable);
  }).catch(() => { enable(); el.className = 'status err'; el.textContent = LOST; });
}
function runPendantStatus() {
  pendantJob('/pendant/status', 'pstatusBtn', (el, r) => {
    el.className = 'status ok';
    el.textContent = 'Connected.' +
      (r.battery_percent != null ? ' Battery ' + r.battery_percent + '%' + (r.charging ? ' (charging)' : '') + '.' : '') +
      (r.storage_used_percent != null ? ' Storage ' + r.storage_used_percent + '% used.' : '') +
      (r.free_pages != null ? ' Free pages: ' + r.free_pages + ' of ' + r.total_pages + '.' : '');
  });
}
function runPendantScan() {
  pendantJob('/pendant/scan', 'pscanBtn', (el, r) => {
    if (!r.pendants.length) { el.className = 'status err'; el.textContent = 'No Pendant found nearby. Tap it to wake it up.'; return; }
    el.className = 'status ok';
    el.textContent = r.pendants.map(p => p.name + (p.current ? ' (the one this app uses)' : ' (not used by this app)') +
      (p.rssi != null ? ', signal ' + p.rssi : '')).join('\\n');
  });
}

function runFree() {
  const btn = document.getElementById('freeBtn');
  const statusEl = document.getElementById('freeStatus');
  const logEl = document.getElementById('freeLog');
  btn.disabled = true;
  showLog(logEl, []);
  statusEl.className = 'status';
  statusEl.textContent = 'Working...';
  const enable = () => { btn.disabled = false; };
  const body = new URLSearchParams({
    count: document.getElementById('freeCount').value,
    confirm: document.getElementById('freeConfirm').value });
  getJson('/free/start', { method: 'POST', body }).then(data => {
    if (data.error) { enable(); statusEl.className = 'status err'; statusEl.textContent = data.error; return; }
    poll(data.job_id, statusEl, logEl, (el, r) => {
      enable();
      document.getElementById('freeConfirm').value = '';
      if (r.ok) {
        el.className = 'status ok';
        el.textContent = 'Deleted ' + r.deleted + ' page(s).' + (r.free_before !== null ? ' Free pages: ' + r.free_before + ' -> ' + r.free_after : '') + (r.note ? '\\n' + r.note : '');
      } else {
        el.className = 'status err';
        el.textContent = 'NOT fully done. Deleted ' + r.deleted + '.\\n' +
          (r.problems.concat(r.stopped_reason ? [r.stopped_reason] : [])).join('\\n');
      }
    }, enable);
  }).catch(() => { enable(); statusEl.className = 'status err'; statusEl.textContent = LOST; });
}

function refreshPhone() {
  getJson('/phone/info').then(d => {
    document.getElementById('phoneInfo').textContent = d.configured
      ? 'Server address:  ' + d.server_url
      : 'Cloud upload is not set up on this Mac yet (python -m pendant.cli login).';
  }).catch(() => {});
}
refreshPhone();

function refreshAuto() {
  getJson('/auto/status').then(d => {
    if (document.activeElement && document.activeElement.closest && document.activeElement.closest('#autoSync,#autoInterval,#autoDelete,#autoConfirm')) return;
    document.getElementById('autoSync').checked = d.auto_sync;
    document.getElementById('autoInterval').value = d.interval_min;
    document.getElementById('autoDelete').checked = d.auto_delete;
    const el = document.getElementById('autoStatus');
    if (el.className.indexOf('err') < 0) {
      el.className = 'status';
      el.textContent = d.message + (d.next_run_in_sec !== null ? '\\nNext automatic sync in about ' + Math.ceil(d.next_run_in_sec / 60) + ' min.' : '');
    }
  }).catch(() => {});
}
function saveAuto() {
  const el = document.getElementById('autoStatus');
  const body = new URLSearchParams({
    auto_sync: document.getElementById('autoSync').checked ? '1' : '0',
    interval_min: document.getElementById('autoInterval').value,
    auto_delete: document.getElementById('autoDelete').checked ? '1' : '0',
    confirm: document.getElementById('autoConfirm').value });
  getJson('/auto/settings', { method: 'POST', body }).then(d => {
    if (d.error) { el.className = 'status err'; el.textContent = d.error; return; }
    el.className = 'status ok'; el.textContent = 'Saved.';
    document.getElementById('autoConfirm').value = '';
    setTimeout(() => { el.className = 'status'; refreshAuto(); }, 1500);
  });
}
refreshAuto();
setInterval(refreshAuto, 15000);

function runExport(kind) {
  const prefix = kind === 'transcript' ? 't_' : 'a_';
  const statusEl = document.getElementById(kind + 'Status');
  const logEl = document.getElementById(kind + 'Log');
  const btn = document.getElementById(kind + 'Btn');
  const start = document.getElementById(prefix + 'start').value;
  const end = document.getElementById(prefix + 'end').value;
  if (!start) { statusEl.className = 'status err'; statusEl.textContent = 'Pick a start date first.'; return; }
  const body = new URLSearchParams({ start_date: start, end_date: end || start });
  if (kind === 'transcript') body.append('format', document.getElementById('t_format').value);
  btn.disabled = true;
  showLog(logEl, []);
  statusEl.className = 'status';
  statusEl.textContent = 'Working...';
  const enable = () => { btn.disabled = false; };
  getJson('/export/' + kind, { method: 'POST', body }).then(data => {
    if (data.error) { enable(); statusEl.className = 'status err'; statusEl.textContent = data.error; return; }
    const note = data.already_running
      ? 'An export for ' + describe(data.params) + ' is already running - showing its progress.'
      : '';
    poll(data.job_id, statusEl, logEl, (el, result, jobId) => {
      enable();
      el.className = 'status ok';
      el.textContent = 'Done: ' + result.filename + '  ';
      const a = document.createElement('a');
      a.className = 'download';
      a.href = '/download/' + jobId;
      a.textContent = 'Download';
      el.appendChild(a);
    }, enable, note);
  }).catch(() => { enable(); statusEl.className = 'status err'; statusEl.textContent = LOST; });
}
</script>
</body>
</html>
"""


@app.route("/")
def index():
    dates = _available_dates()
    dates_text = ", ".join(dates) if dates else "None yet - run Sync first."
    return PAGE.replace("{{ dates_text }}", dates_text)


def _sync_task(job: Job, want_upload: bool = True) -> dict:
    from .ble_client import PendantClient, resolve_pendant_address
    from .sync_state import SyncState

    async def run():
        address = await resolve_pendant_address(job.log_line)
        client = PendantClient(address, log=job.log_line)
        connected = await client.connect()
        if not connected:
            raise RuntimeError("Could not connect to the Pendant - see the log for details.")
        recorder = None
        try:
            state = SyncState()
            from .capture import capture_enabled, start_capture

            if capture_enabled():
                recorder = start_capture(client, state, job.log_line)
            await client.sync_time()
            result = await client.sync_recordings(state)
            return {
                "pages_received": result.pages_received,
                "pages_new": result.pages_new,
                "recordings_saved": len(result.recordings_saved),
                "any_encrypted": result.any_encrypted,
            }
        finally:
            if recorder is not None:
                recorder.close_quietly()
            await client.disconnect()

    started = time.time()
    try:
        summary = asyncio.run(run())
    except Exception as exc:
        help_text = friendly_ble_error(exc)
        if help_text is None:
            raise
        raise RuntimeError(help_text) from exc
    summary["download_s"] = round(time.time() - started)
    if want_upload:
        from .uploader import safe_upload_after_sync

        upload_started = time.time()
        up = safe_upload_after_sync(job.log_line)
        summary["upload_s"] = round(time.time() - upload_started)
        if up is not None:
            summary["upload"] = up.summary()
            summary["upload_failed"] = len(up.failed)
        else:
            from .uploader import load_config

            if load_config() is not None:
                summary["upload_failed"] = 1  # configured but the upload itself errored
    return summary


@app.route("/sync", methods=["POST"])
def sync_route():
    want_upload = request.form.get("upload", "1") != "0"
    job_id, started_new = start_job(lambda job: _sync_task(job, want_upload), key="sync", params={})
    return _job_response(job_id, started_new)


def _free_task(job: Job, count, require_cloud: bool = False) -> dict:
    """Delete the OLDEST `count` pages (None = every backed-up page) from the
    Pendant. All safety gates live in erase_pages.py and are not bypassed."""
    from . import config
    from .backup_check import verify_backup
    from .ble_client import PendantClient, resolve_pendant_address
    from .erase_pages import MAX_BATCH, delete_oldest_pages
    from .sync_state import SyncState

    if count is not None and count > MAX_BATCH:
        raise RuntimeError(f"At most {MAX_BATCH} pages per run.")
    from .page_index import PageIndexMap
    from .safe_delete import cloud_checker, plan_safe_delete

    job.log_line("Checking that every downloaded page is safely saved on this computer...")
    report = verify_backup(decode=True, log=job.log_line)
    state = SyncState()

    # Never delete today's recordings, and (when the cloud is set up) only
    # pages the cloud server itself confirms it holds.
    checker = cloud_checker()
    if require_cloud and checker is None:
        raise RuntimeError("Cloud upload is not set up, so nothing is deleted automatically.")
    job.log_line("Confirming with the cloud that older recordings are safely stored there...")
    page_map = PageIndexMap(config.SYNC_STATE_PATH.with_name("page_index.json"))
    from .uploader import load_config

    cfg = load_config()
    plan = plan_safe_delete(
        page_map, config.RECORDINGS_DIR, cloud_unknown=checker,
        local_only_before=cfg.since if cfg else None,
        max_pages=count if count is not None else 100_000,
        progress=job.log_line,
    )
    allowed = plan.count if count is None else min(count, plan.count)
    job.log_line(f"Safe to delete: {plan.count} page(s). "
                 + (f"Stopped because: {plan.reason_stopped}" if plan.reason_stopped else ""))
    if allowed < 1:
        return {"ok": True, "deleted": 0, "problems": [], "stopped_reason": "",
                "free_before": None, "free_after": None,
                "note": f"Nothing safe to delete yet. {plan.reason_stopped}"}
    if require_cloud:  # automatic mode: do the one-page proof itself the first time
        from .erase_pages import _read_proof

        proof = _read_proof(config.DATA_DIR / "erase_proof.json")
        if allowed > 1 and not (proof and proof.get("ok")):
            job.log_line("First automatic delete: removing just 1 page as the safety proof.")
            allowed = 1
    count = allowed

    async def run():
        address = await resolve_pendant_address(job.log_line)
        client = PendantClient(address, log=job.log_line)
        if not await client.connect():
            raise RuntimeError("Could not connect to the Pendant - see the log for details.")
        try:
            try:
                await client.sync_time()
            except Exception as exc:  # best effort, same as the CLI
                job.log_line(f"[warn] clock sync skipped: {exc}")
            status = (await client.get_status()).get("storage_pages")
            if not status or int(status["oldest"]) != plan.oldest:
                raise RuntimeError(
                    "The Pendant's storage changed since the last sync. Run Sync again, then retry. "
                    "Nothing was deleted.")
            return await delete_oldest_pages(
                client, count, report=report, sync_state=state,
                proof_path=config.DATA_DIR / "erase_proof.json", log=job.log_line,
            )
        finally:
            await client.disconnect()

    try:
        result = asyncio.run(run())
    except Exception as exc:
        help_text = friendly_ble_error(exc)
        if help_text is None:
            raise
        raise RuntimeError(help_text) from exc
    before, after = result.before, result.after or result.before
    _remember_status(after)
    return {
        "ok": result.ok,
        "deleted": result.deleted,
        "problems": result.problems,
        "stopped_reason": result.stopped_reason,
        "free_before": before["free"] if before else None,
        "free_after": after["free"] if after else None,
        "note": plan.reason_stopped,
    }


@app.route("/free/start", methods=["POST"])
def free_start_route():
    """Permanently deletes the oldest Pendant pages that are provably backed up.
    Needs the typed word ERASE. 'count' is a number or 'all'."""
    from .protocol import ERASE_CONFIRMATION

    if request.form.get("confirm", "").strip() != ERASE_CONFIRMATION:
        return jsonify({"error": f"Type {ERASE_CONFIRMATION} in the box first. Nothing was deleted."})
    raw = request.form.get("count", "1").strip().lower()
    if raw == "all":
        count = None
    elif raw.isdigit() and int(raw) >= 1:
        count = int(raw)
    else:
        return jsonify({"error": "Enter a whole number of pages (1 or more), or all."})
    job_id, started_new = start_job(lambda job: _free_task(job, count), key="free", params={"count": raw})
    return _job_response(job_id, started_new)


# --- automatic mode -----------------------------------------------------------

_auto_state = {"message": "Waiting for the first automatic run.", "last_job": None}


def _wait(job_id: str) -> Job:
    import time

    while True:
        job = get_job(job_id)
        if job is not None and job.status != "running":
            return job
        time.sleep(2)


def _timing_text(summary: dict) -> str:
    """' (download 2m 12s, upload 14s)' so a slow cycle shows where the time went."""
    def fmt(seconds: int) -> str:
        minutes, sec = divmod(int(seconds), 60)
        return f"{minutes}m {sec}s" if minutes else f"{sec}s"

    parts = []
    if "download_s" in summary:
        parts.append(f"download {fmt(summary['download_s'])}")
    if "upload_s" in summary:
        parts.append(f"upload {fmt(summary['upload_s'])}")
    return f" ({', '.join(parts)})" if parts else ""


def _auto_cycle(settings: dict) -> None:
    """One automatic round: sync (+ upload), then, only if approved, delete."""
    from .automation import auto_delete_blockers

    job_id, started_new = start_job(lambda job: _sync_task(job, True), key="sync", params={"auto": True})
    job = _wait(job_id)
    if job.status != "done":
        _auto_state["message"] = f"Automatic sync could not finish: {job.error}. Will try again in a few minutes."
        _get_runner().retry_soon = True
        return
    summary = job.result or {}
    _auto_state["message"] = (
        f"Automatic sync OK: {summary.get('pages_new', 0)} new pages, "
        f"{summary.get('recordings_saved', 0)} recordings saved."
        f"{_timing_text(summary)}"
    )
    if summary.get("upload_failed"):
        # e.g. the cloud server was still starting after a reboot: look again soon.
        _get_runner().retry_soon = True
    if not settings.get("auto_delete"):
        return
    blockers = auto_delete_blockers(summary)
    if blockers:
        _get_runner().retry_soon = True
        _auto_state["message"] += " Auto-delete skipped: " + "; ".join(blockers) + "."
        return
    free_id, _ = start_job(lambda j: _free_task(j, None, require_cloud=True), key="free", params={"count": "all", "auto": True})
    fjob = _wait(free_id)
    if fjob.status != "done" or not fjob.result:
        _auto_state["message"] += f" Auto-delete failed: {fjob.error}."
    elif not fjob.result["ok"]:
        why = "; ".join(fjob.result["problems"]) or fjob.result["stopped_reason"]
        _auto_state["message"] += f" Auto-delete did not run: {why}"
    else:
        _auto_state["message"] += f" Auto-deleted {fjob.result['deleted']} old Pendant pages (all safely backed up)."


_runner = None


def _get_runner():
    global _runner
    from .automation import AutoRunner

    if _runner is None:
        _runner = AutoRunner(_auto_cycle)
    return _runner


@app.route("/auto/status")
def auto_status_route():
    from .automation import load_settings

    settings = load_settings()
    runner = _get_runner()
    nxt = runner.next_run_in(settings)
    return jsonify({**settings, "message": _auto_state["message"],
                    "next_run_in_sec": None if nxt is None else int(nxt)})


@app.route("/auto/settings", methods=["POST"])
def auto_settings_route():
    from .automation import update_settings

    form = request.form
    try:
        interval = int(form.get("interval_min", "30"))
    except ValueError:
        return jsonify({"error": "Minutes must be a number."})
    try:
        update_settings(
            auto_sync=form.get("auto_sync") == "1",
            interval_min=interval,
            auto_delete=form.get("auto_delete") == "1",
            confirm=form.get("confirm", ""),
        )
    except ValueError as exc:
        return jsonify({"error": str(exc)})
    return jsonify({"ok": True})


def _lan_ip() -> str:
    """This Mac's address on the local network (what a phone on the same Wi-Fi can reach)."""
    import socket

    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("10.255.255.255", 1))  # no packet is sent
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


@app.route("/phone/info")
def phone_info_route():
    """Shown only on this Mac's own page (127.0.0.1)."""
    from urllib.parse import urlparse

    from . import uploader

    cfg = uploader.load_config()
    if cfg is None:
        return jsonify({"configured": False})
    url = urlparse(cfg.api_url)
    port = url.port or (443 if url.scheme == "https" else 80)
    server = cfg.api_url if url.hostname not in ("localhost", "127.0.0.1") else f"{url.scheme}://{_lan_ip()}:{port}"
    return jsonify({"configured": True, "server_url": server, "api_key": cfg.api_key})


# --- Pendant connection check (read-only) -------------------------------------

_PENDANT_KEYS = ("sync", "free", "pendant-status", "pendant-scan")


def _pendant_busy() -> bool:
    """True while any job that talks to the Pendant is running (it only talks to one thing at a time)."""
    from . import jobs

    with jobs._lock:
        return any(j.status == "running" and j.key in _PENDANT_KEYS for j in jobs._jobs.values())


def _remember_status(pages) -> None:
    """Keeps the last storage numbers we saw, so the page can always show them."""
    import json
    import time

    from . import config

    try:
        if pages and pages.get("total"):
            (config.DATA_DIR / "last_pendant_status.json").write_text(json.dumps(
                {"time": time.time(), "free": int(pages["free"]), "total": int(pages["total"])}))
    except (OSError, KeyError, TypeError, ValueError):
        pass


@app.route("/overview")
def overview_route():
    """One plain summary for the top of the page: storage, what happened last, what happens next."""
    import json

    from . import config
    from .automation import load_settings

    last = None
    try:
        last = json.loads((config.DATA_DIR / "last_pendant_status.json").read_text())
    except (OSError, ValueError):
        pass
    settings = load_settings()
    nxt = _get_runner().next_run_in(settings)
    return jsonify({
        "storage": last,
        "auto_on": bool(settings["auto_sync"]),
        "message": _auto_state["message"],
        "next_run_in_min": None if nxt is None else int(nxt // 60),
    })


_BUSY_MSG = "The Pendant is busy right now (syncing or freeing space). Try again when that is finished."


@app.route("/pendant/status", methods=["POST"])
def pendant_status_route():
    """Connects, reads battery and storage, disconnects. Sends only get_device_status."""
    if _pendant_busy():
        return jsonify({"error": _BUSY_MSG})

    def task(job: Job) -> dict:
        from .ble_client import PendantClient, resolve_pendant_address

        async def run():
            address = await resolve_pendant_address(job.log_line)
            client = PendantClient(address, log=job.log_line)
            if not await client.connect():
                raise RuntimeError("Could not connect to the Pendant. Tap it to wake it up and try again.")
            try:
                st = await client.get_status()
            finally:
                await client.disconnect()
            bat = st.get("battery") or {}
            pages = st.get("storage_pages") or {}
            _remember_status(pages)
            return {
                "address": address,
                "battery_percent": bat.get("level"),
                "charging": bat.get("charging"),
                "storage_used_percent": st.get("storage_used_percent"),
                "free_pages": pages.get("free"),
                "total_pages": pages.get("total"),
            }

        try:
            return asyncio.run(run())
        except Exception as exc:
            help_text = friendly_ble_error(exc)
            if help_text is None:
                raise
            raise RuntimeError(help_text) from exc

    job_id, started_new = start_job(task, key="pendant-status", params={})
    return _job_response(job_id, started_new)


@app.route("/pendant/scan", methods=["POST"])
def pendant_scan_route():
    """Lists Pendants in range. Read-only: saves and changes nothing."""
    if _pendant_busy():
        return jsonify({"error": _BUSY_MSG})

    def task(job: Job) -> dict:
        from .ble_client import scan_for_pendants

        try:
            saved = get_pendant_address()
        except RuntimeError:
            saved = None
        found = [r for r in asyncio.run(scan_for_pendants(8.0)) if r.is_pendant]
        return {"pendants": [
            {"name": r.name or "Pendant", "address": r.address, "rssi": r.rssi,
             "current": r.address == saved}
            for r in found
        ]}

    job_id, started_new = start_job(task, key="pendant-scan", params={})
    return _job_response(job_id, started_new)


@app.route("/upload/status")
def upload_status_route():
    from . import uploader

    return jsonify({"configured": uploader.load_config() is not None,
                    "lines": uploader.status_lines()})


@app.route("/upload", methods=["POST"])
def upload_route():
    """Uploads already-saved recordings to the cloud. Touches no device."""
    def task(job: Job) -> dict:
        from . import uploader

        cfg = uploader.load_config()
        if cfg is None:
            raise RuntimeError("Cloud upload is not set up. Run: python -m pendant.cli login")
        result = uploader.upload_pending(cfg, job.log_line)
        return {"summary": result.summary(), "failed": len(result.failed)}

    job_id, started_new = start_job(task, key="upload", params={})
    return _job_response(job_id, started_new)


@app.route("/backup/check", methods=["POST"])
def backup_check_route():
    """Read-only: proves every downloaded page is saved intact on this
    computer. Touches no device and deletes nothing."""
    def task(job: Job) -> dict:
        from .backup_check import verify_backup

        report = verify_backup(decode=True, log=job.log_line)
        return {
            "ok": report.ok,
            "lines": report.summary_lines(),
            "recordings_verified": len(report.verified_groups),
            "recordings_with_problems": len(report.problem_groups),
            "pages_verified": report.pages_verified,
        }

    job_id, started_new = start_job(task, key="backup-check", params={})
    return _job_response(job_id, started_new)


def _export_dates():
    start_date = request.form.get("start_date", "")
    end_date = request.form.get("end_date") or start_date
    return start_date, end_date


@app.route("/export/transcript", methods=["POST"])
def export_transcript_route():
    start_date, end_date = _export_dates()
    output_format = request.form.get("format", "md")
    if not start_date:
        return jsonify({"error": "Pick a start date first."}), 400
    if output_format not in ("md", "txt", "json"):
        return jsonify({"error": f"Unknown format {output_format!r}"}), 400

    params = {"start_date": start_date, "end_date": end_date, "format": output_format}
    args = ["transcribe", start_date, "--format", output_format]
    if end_date != start_date:
        args += ["--to", end_date]
    job_id, started_new = _start_cli_job("export:transcript", params, *args)
    return _job_response(job_id, started_new)


@app.route("/export/audio", methods=["POST"])
def export_audio_route():
    start_date, end_date = _export_dates()
    if not start_date:
        return jsonify({"error": "Pick a start date first."}), 400

    params = {"start_date": start_date, "end_date": end_date}
    job_id, started_new = _start_cli_job(
        "export:audio", params, "combine-audio", start_date, "--to", end_date
    )
    return _job_response(job_id, started_new)


_JOB_TITLES = {"sync": "Syncing the Pendant", "free": "Freeing Pendant storage",
               "pendant-status": "Checking the Pendant", "pendant-scan": "Looking for Pendants",
               "export:transcript": "Making a transcript", "export:audio": "Making combined audio",
               "upload": "Uploading to the cloud", "backup": "Checking the backup"}


@app.route("/activity")
def activity_route():
    """Every job running right now (including ones started by Automatic mode), with its newest log lines."""
    from . import jobs

    with jobs._lock:
        running = [j for j in jobs._jobs.values() if j.status == "running"]
    return jsonify({"running": [
        {"title": _JOB_TITLES.get(j.key or "", j.key or "Working"),
         "lines": [ln for ln in j.log[-14:] if not ln.lstrip().startswith("[debug]")]}
        for j in running]})


@app.route("/jobs/<job_id>")
def job_status_route(job_id):
    job = get_job(job_id)
    if job is None:
        return jsonify({"status": "error", "error": "Unknown job", "log": []}), 404
    return jsonify({"status": job.status, "result": job.result, "error": job.error, "log": job.log[-200:]})


@app.route("/download/<job_id>")
def download_route(job_id):
    """Serves the file a completed export job produced. The path always
    comes from the job's own result (computed server-side by our own export
    functions), never from user input, so there's no path-traversal risk."""
    job = get_job(job_id)
    if job is None or job.status != "done" or not job.result or "path" not in job.result:
        return "File not found", 404
    path = Path(job.result["path"])
    if not path.exists():
        return "File not found", 404
    return send_file(path, as_attachment=True, download_name=path.name)


def run(host: str = "127.0.0.1", port: int = 5151) -> None:
    _get_runner().start()
    app.run(host=host, port=port, debug=False)
