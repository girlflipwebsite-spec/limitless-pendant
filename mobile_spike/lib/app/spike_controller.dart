import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../background/android_service.dart';
import '../ble/ble_transport.dart';
import '../ble/connection_supervisor.dart';
import '../ble/pendant_transport.dart';
import '../ble/replay_transport.dart';
import '../log/spike_logger.dart';
import '../sync/expected.dart';
import '../sync/seen_pages.dart';
import '../sync/sync_engine.dart';

/// Wires the pieces together for the single spike screen.
class SpikeController extends ChangeNotifier {
  SpikeController._(this.logger, this._docs, this._seen, this._transport, this._supervisor);

  final SpikeLogger logger;
  final Directory _docs;
  final SeenPages _seen;
  final BleTransport _transport;
  final ConnectionSupervisor _supervisor;
  final AndroidKeepAlive _keepAlive = AndroidKeepAlive();
  bool _busy = false;
  bool get busy => _busy;

  File get _autoResumeFile => File('${_docs.path}/auto_connect.flag');

  static Future<SpikeController> create() async {
    final docs = await getApplicationDocumentsDirectory();
    final info = await PackageInfo.fromPlatform();
    final header = 'Rememo BLE spike v${info.version} (build ${info.buildNumber}) '
        '[${Platform.operatingSystem} ${Platform.operatingSystemVersion}]';
    final logger = SpikeLogger(file: File('${docs.path}/spike_log.txt'), header: header);
    final seen = await SeenPages.load(File('${docs.path}/seen_pages.json'));
    final transport = BleTransport(
      log: logger.log,
      idStore: PendantIdStore(File('${docs.path}/pendant_id.txt')),
    );
    final supervisor = ConnectionSupervisor(transport, logger.log);
    final c = SpikeController._(logger, docs, seen, transport, supervisor);
    await c._init();
    return c;
  }

  Future<void> _init() async {
    logger.logAppStart();
    logger.log('Seen-page set: ${_seen.length} pages remembered from earlier syncs');
    await _transport.init();

    _transport.connectionState.listen((s) {
      logger.log('Connection state: ${s.name}');
      unawaited(_keepAlive.updateText('Pendant: ${s.name}'));
    });

    // A cold start after the user has tapped Connect once (for example iOS
    // relaunching the app through state restoration, or Android restarting
    // the process) picks the connection back up by itself.
    if (await _autoResumeFile.exists()) {
      logger.log('Resuming automatic connection (Connect was tapped in an earlier run)');
      await _startConnection();
    }
  }

  Future<void> _startConnection() async {
    logger.log('Android foreground service: ${await _keepAlive.start()}');
    _supervisor.start();
  }

  Future<void> onConnect() async {
    if (_supervisor.isRunning) {
      logger.log('Already connecting/connected (state: ${_transport.state.name})');
      return;
    }
    await _autoResumeFile.writeAsString('1');
    await _startConnection();
  }

  Future<void> onForget() async {
    await _transport.forgetPendant();
    if (await _autoResumeFile.exists()) await _autoResumeFile.delete();
    logger.log('Forgot the saved Pendant. Now close the app fully, open it again, tap Connect: it will scan and pick the nearest Pendant.');
  }

  Future<void> onSync() async {
    if (_busy) return;
    if (_transport.state != TransportState.connected) {
      logger.log('Not connected: tap Connect and wait for "Connected to Pendant" first');
      return;
    }
    await _run(() async {
      try {
        final engine = SyncEngine(transport: _transport, log: logger.log, seen: _seen);
        final report = await engine.sync();
        _reportEncryption(report);
      } catch (e) {
        logger.log('Sync failed: $e');
      }
    });
  }

  void _reportEncryption(SyncReport report) {
    if (report.anyEncrypted) {
      logger.log('!!! ENCRYPTED AUDIO: ${report.encryptedPages} pages. Send this log to the developer.');
    }
  }

  /// Replays the bundled fixture through the whole protocol + sync flow, then
  /// compares with expected.json, then replays again on the same seen-set to
  /// show the "already seen" accounting. Needs no Pendant.
  Future<void> onReplay() async {
    if (_busy) return;
    await _run(() async {
      try {
        final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
        final notifs = manifest
            .listAssets()
            .where((a) => a.startsWith('assets/fixtures/') && a.endsWith('/notifications.jsonl'))
            .toList()
          ..sort();
        if (notifs.isEmpty) {
          logger.log('Replay: no fixtures found under assets/fixtures/');
          return;
        }
        final path = notifs.first;
        logger.log('Replay: using $path (${notifs.length} fixture(s) bundled)');
        final dir = path.substring(0, path.length - 'notifications.jsonl'.length);
        final events = parseNotificationsJsonl(await rootBundle.loadString(path));
        Object? expected;
        try {
          expected = jsonDecode(await rootBundle.loadString('${dir}expected.json'));
        } catch (_) {
          logger.log('Replay: no expected.json next to the fixture; skipping comparison');
        }

        final seen = SeenPages(); // in memory only: never touches real sync state
        for (var pass = 1; pass <= 2; pass++) {
          final transport = ReplayTransport(events, speed: 20);
          await transport.connect();
          logger.log('Replay pass $pass of 2');
          final report = await SyncEngine(
            transport: transport,
            log: logger.log,
            seen: seen,
            commandTimeout: const Duration(seconds: 2),
            idleTimeout: const Duration(seconds: 2),
            firstPageTimeout: const Duration(seconds: 5),
          ).sync();
          await transport.dispose();
          if (pass == 1 && expected != null) {
            final diffs = compareWithExpected(report, expected);
            logger.log(diffs.isEmpty
                ? 'Replay RESULT: MATCHES expected.json (${report.recordings.length} recordings)'
                : 'Replay RESULT: MISMATCH: ${diffs.join('; ')}');
          } else if (pass == 2) {
            logger.log('Replay second pass: new=${report.pagesNew} already_seen=${report.pagesAlreadySeen} '
                '(new should be 0)');
          }
        }
      } catch (e) {
        logger.log('Replay failed: $e');
      }
    });
  }

  Future<void> onShareLog() async {
    try {
      final tmp = await getTemporaryDirectory();
      final file = await logger.exportForSharing(tmp);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        subject: 'Rememo BLE spike log',
      ));
    } catch (e) {
      logger.log('Share Log failed: $e');
    }
  }

  Future<void> _run(Future<void> Function() body) async {
    _busy = true;
    notifyListeners();
    try {
      await body();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
