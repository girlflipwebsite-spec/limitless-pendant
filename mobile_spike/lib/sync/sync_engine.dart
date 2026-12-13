import 'dart:async';
import 'dart:typed_data';

import '../ble/pendant_transport.dart';
import '../gen/pendant.pb.dart';
import '../protocol/commands.dart';
import '../protocol/envelope.dart';
import '../protocol/responses.dart';
import 'recordings.dart';
import 'seen_pages.dart';

class SyncReport {
  int pagesReceived = 0;
  int pagesNew = 0;
  int pagesAlreadySeen = 0;

  /// Bytes of plaintext codec_beamforming_data across ALL received pages.
  int opusBytesReceived = 0;

  /// Pages whose audio arrived in encrypted_codec_beamforming_data.
  int encryptedPages = 0;
  int encryptedBytes = 0;
  int pagesWithError = 0;

  /// True when the link dropped before the download finished.
  bool interrupted = false;
  List<RecordingSummary> recordings = [];

  bool get anyEncrypted => encryptedPages > 0;
}

/// Runs the spike's sync flow over any [PendantTransport]:
/// set_current_time, get_device_status, get_device_info, then
/// download_flash_pages (batch). Only allowlisted commands are ever built.
class SyncEngine {
  SyncEngine({
    required this.transport,
    required this.log,
    required this.seen,
    this.persist,
    this.commandTimeout = const Duration(seconds: 15),
    this.idleTimeout = const Duration(seconds: 30),
    this.firstPageTimeout = const Duration(seconds: 60),
    this.maxTotal = const Duration(minutes: 30),
    this.pollInterval = const Duration(milliseconds: 100),
  });

  final PendantTransport transport;
  final void Function(String) log;
  final SeenPages seen;

  /// Called with the new recordings BEFORE the seen-page set is saved, so a
  /// crash can never leave pages marked as seen but not stored anywhere.
  final Future<void> Function(List<RecordingSummary>)? persist;

  /// How long to wait for a reply to each info/status/clock command.
  final Duration commandTimeout;

  /// The download ends after this long with no new page (30 s).
  final Duration idleTimeout;

  /// Allowance for the very first page to arrive (same as the Mac tool).
  final Duration firstPageTimeout;
  final Duration maxTotal;
  final Duration pollInterval;

  final CommandBuilder _commands = CommandBuilder();
  final FragmentReassembler _reassembler = FragmentReassembler();
  final Map<PendantAllMsg_Content, PendantAllMsg> _latest = {};
  final Map<PendantAllMsg_Content, Completer<PendantAllMsg>> _waiters = {};
  final List<DownloadedPage> _pages = [];
  final Stopwatch _clock = Stopwatch();
  int _lastPageAtMs = -1;
  int _pagesWithError = 0;
  int _notifCount = 0;
  bool _running = false;

  bool get isRunning => _running;

  Future<SyncReport> sync() async {
    if (_running) throw StateError('A sync is already running');
    if (transport.state != TransportState.connected) {
      throw StateError('Not connected to the Pendant');
    }
    _running = true;
    _reset();
    final report = SyncReport();
    final startedAt = DateTime.now();
    log('Sync started');

    final notifSub = transport.notifications.listen(_onNotification);
    var dropped = false;
    final stateSub = transport.connectionState.listen((s) {
      if (s == TransportState.disconnected) dropped = true;
    });

    try {
      var answered = 0;
      if (await _bestEffort('set_current_time', PendantAllMsg_Content.setCurrentTimeResponse)) answered++;
      if (await _bestEffort('get_device_status', PendantAllMsg_Content.deviceStatus)) answered++;
      if (await _bestEffort('get_device_info', PendantAllMsg_Content.deviceInfo)) answered++;
      if (answered == 0) {
        log('WARNING: the Pendant answered none of the three setup commands. '
            'It may be connected to another app or phone (it only talks to one '
            'device at a time), or asleep: tap it and try again.');
      }

      log('Downloading (batch mode, ends after ${idleTimeout.inSeconds}s with no new page)...');
      await _write('download_flash_pages');
      log('  download command accepted by the Pendant, waiting for pages');

      var nextProgress = 500;
      var nextBeat = 10000;
      while (true) {
        await Future<void>.delayed(pollInterval);
        final now = _clock.elapsedMilliseconds;
        final count = _pages.length;
        if (now >= nextBeat) {
          log('  waiting: $count pages, $_notifCount notifications received, '
              '${now ~/ 1000}s into the download');
          nextBeat += 10000;
        }
        if (count >= nextProgress) {
          log('  ...$count pages received so far (${now ~/ 1000}s)');
          nextProgress += 500;
        }
        if (dropped || transport.state != TransportState.connected) {
          report.interrupted = true;
          log('WARNING: connection dropped during the download; '
              'keeping the $count pages received so far');
          break;
        }
        if (count > 0 && _lastPageAtMs >= 0) {
          if (now - _lastPageAtMs > idleTimeout.inMilliseconds) break;
        } else if (now > firstPageTimeout.inMilliseconds) {
          log('WARNING: no pages received from the Pendant');
          break;
        }
        if (now > maxTotal.inMilliseconds) {
          log('WARNING: download hit the overall time limit; sync again to continue');
          break;
        }
      }
      log('Download finished: ${_pages.length} pages in ${_clock.elapsed.inSeconds}s');

      _process(report);
      await persist?.call(report.recordings);
      await seen.save();
    } finally {
      await notifSub.cancel();
      await stateSub.cancel();
      _running = false;
    }

    log('Sync finished in ${DateTime.now().difference(startedAt).inSeconds}s: '
        'pages=${report.pagesReceived} new=${report.pagesNew} '
        'already_seen=${report.pagesAlreadySeen} '
        'opus_bytes=${report.opusBytesReceived} '
        'recordings=${report.recordings.length}'
        '${report.interrupted ? " (INTERRUPTED)" : ""}');
    return report;
  }

  void _reset() {
    _reassembler.clear();
    _latest.clear();
    _waiters.clear();
    _pages.clear();
    _lastPageAtMs = -1;
    _pagesWithError = 0;
    _notifCount = 0;
    _clock
      ..reset()
      ..start();
  }

  Future<void> _write(String cmd) async {
    final bytes = _commands.create(cmd); // throws for anything not allowlisted
    log('  sending $cmd (${bytes.length} bytes, write-with-response)');
    await transport.write(bytes);
  }

  /// Sends [cmd] and waits for [expect]. Failure is logged, never fatal: the
  /// download is what matters.
  Future<bool> _bestEffort(String cmd, PendantAllMsg_Content expect) async {
    try {
      await _write(cmd);
      final msg = _latest[expect] ??
          await (_waiters[expect] = Completer<PendantAllMsg>())
              .future
              .timeout(commandTimeout);
      _describe(msg);
      return true;
    } on TimeoutException {
      log('  WARNING: no response to $cmd within ${commandTimeout.inSeconds}s');
    } catch (e) {
      log('  WARNING: $cmd failed: $e');
    } finally {
      _waiters.remove(expect);
    }
    return false;
  }

  void _describe(PendantAllMsg msg) {
    switch (msg.whichContent()) {
      case PendantAllMsg_Content.setCurrentTimeResponse:
        log('  clock sync: success=${msg.setCurrentTimeResponse.success}');
      case PendantAllMsg_Content.deviceStatus:
        final s = msg.deviceStatus;
        final total = s.storageState.totalCapturePages;
        final free = s.storageState.freeCapturePages;
        final used = total > 0 ? ((total - free) * 100 / total).round() : 0;
        log('  device status: storage $used% used ($free of $total pages free), '
            'recording=${s.recordingStatus.recordingState.name}');
      case PendantAllMsg_Content.deviceInfo:
        log('  device info: firmware ${msg.deviceInfo.firmwareVersion}');
      default:
        break;
    }
  }

  void _onNotification(Uint8List data) {
    _notifCount++;
    final Uint8List? payload;
    try {
      payload = _reassembler.add(data);
    } on FormatException catch (e) {
      log('  [warn] ${e.message}');
      return;
    }
    if (payload == null) return; // waiting for more fragments

    final PendantAllMsg msg;
    try {
      msg = parseResponse(payload);
    } catch (e) {
      log('  [warn] failed to parse response payload: $e');
      return;
    }

    final type = msg.whichContent();
    if (type == PendantAllMsg_Content.storageBuffer) {
      _onStorageBuffer(msg.storageBuffer);
      return;
    }
    if (type == PendantAllMsg_Content.batteryStatus) {
      log('  battery: ${msg.batteryStatus.soc}% (${msg.batteryStatus.state.name})');
    }
    _latest[type] = msg;
    final waiter = _waiters.remove(type);
    if (waiter != null && !waiter.isCompleted) waiter.complete(msg);
  }

  void _onStorageBuffer(StorageBufferMsg buf) {
    _lastPageAtMs = _clock.elapsedMilliseconds;
    if (buf.flashPageError != FlashPageError.FLASH_PAGE_ERROR_NONE) {
      _pagesWithError++;
      log('  [warn] flash page reported error ${buf.flashPageError.name}, skipping');
      return;
    }
    try {
      _pages.add(DownloadedPage(
        key: PageKey(buf.session, buf.run, buf.seq.toInt()),
        index: buf.index,
        audio: extractAudioFromFlashPage(buf.flashPage),
      ));
    } catch (e) {
      _pagesWithError++;
      log('  [warn] could not parse flash page: $e');
    }
  }

  void _process(SyncReport report) {
    report.pagesReceived = _pages.length;
    report.pagesWithError = _pagesWithError;
    final assembler = RecordingAssembler();

    for (final page in _pages) {
      report.opusBytesReceived += page.audio.opusData.length;
      if (page.audio.isEncrypted) {
        report.encryptedPages++;
        report.encryptedBytes += page.audio.encryptedBytes;
      }
      if (seen.isNew(page.key)) {
        report.pagesNew++;
        assembler.addPage(page);
        seen.markSeen(page.key);
      } else {
        report.pagesAlreadySeen++;
      }
    }
    report.recordings = assembler.finish();

    if (report.anyEncrypted) {
      log('!!! ENCRYPTED AUDIO DETECTED: ${report.encryptedPages} page(s), '
          '${report.encryptedBytes} bytes arrived in '
          'encrypted_codec_beamforming_data. These recordings cannot be played. '
          'STOP and tell the developer: this is a decision for the client '
          '(CLAUDE.md Section 7.4). The app does NOT attempt to decrypt or rekey.');
    }
  }
}
