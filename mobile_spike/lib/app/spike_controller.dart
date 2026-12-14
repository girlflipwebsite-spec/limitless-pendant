import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../background/android_service.dart';
import '../api/cloud_api.dart';
import '../ble/ble_transport.dart';
import '../ble/connection_supervisor.dart';
import '../ble/pendant_transport.dart';
import '../ble/replay_transport.dart';
import '../log/spike_logger.dart';
import '../sync/expected.dart';
import '../sync/seen_pages.dart';
import '../sync/sync_engine.dart';
import '../upload/settings.dart';
import '../upload/uploader.dart';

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

  // --- user-facing app state (Home screen) ---
  late AppSettings settings;
  late PendingStore pending;
  String status = 'Not connected';
  String lastResult = '';
  DateTime? lastSyncAt;
  Timer? _autoTimer;
  /// Bumped after every sync so lists on screen reload.
  int dataVersion = 0;
  String get connectionName => _transport.state.name;

  File get _settingsFile => File('${_docs.path}/settings.json');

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
    c.settings = await AppSettings.load(c._settingsFile);
    c.pending = PendingStore(Directory('${docs.path}/pending_upload'));
    await c._init();
    return c;
  }

  Future<void> _init() async {
    logger.logAppStart();
    logger.log('Seen-page set: ${_seen.length} pages remembered from earlier syncs');
    await _transport.init();

    _transport.connectionState.listen((s) {
      logger.log('Connection state: ${s.name}');
      status = s == TransportState.connected ? 'Connected to your Pendant' : 'Pendant: ${s.name}';
      notifyListeners();
      unawaited(_keepAlive.updateText('Pendant: ${s.name}'));
    });

    // A cold start after the user has tapped Connect once (for example iOS
    // relaunching the app through state restoration, or Android restarting
    // the process) picks the connection back up by itself.
    if (await _autoResumeFile.exists()) {
      logger.log('Resuming automatic connection (Connect was tapped in an earlier run)');
      await _startConnection();
    }
    _scheduleAuto();
    unawaited(_autoTick());
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  void _scheduleAuto() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(Duration(minutes: settings.syncEveryMin), (_) => _autoTick());
  }

  /// The cloud connection for lists and audio, or null until the user signs in.
  CloudApi? get api => settings.configured
      ? CloudApi(serverUrl: settings.serverUrl, apiKey: settings.apiKey)
      : null;

  Future<void> signIn({
    required String serverUrl,
    required String email,
    required String password,
    bool createAccount = false,
  }) async {
    final url = normalizeUrl(serverUrl);
    final key = await CloudApi.signIn(
      serverUrl: url,
      email: email,
      password: password,
      createAccount: createAccount,
    );
    settings
      ..serverUrl = url
      ..apiKey = key
      ..email = email.trim();
    await saveSettings();
    dataVersion++;
    notifyListeners();
    unawaited(_autoTick());
  }

  /// Makes the lists on screen reload (pull to refresh).
  void refreshLists() {
    dataVersion++;
    notifyListeners();
  }

  Future<void> signOut() async {
    settings
      ..apiKey = ''
      ..email = '';
    await saveSettings();
  }

  Future<void> _autoTick() async {
    if (!settings.autoSync || _busy || !settings.configured) return;
    await syncAndUpload();
  }

  Future<void> saveSettings() async {
    await settings.save(_settingsFile);
    _scheduleAuto();
    notifyListeners();
  }

  /// The one-button flow: connect if needed, download new recordings,
  /// save them on the phone, upload them, report in plain words.
  Future<void> syncAndUpload() async {
    if (_busy) return;
    await _run(() async {
      try {
        if (!_supervisor.isRunning) {
          await _autoResumeFile.writeAsString('1');
          await _startConnection();
        }
        status = 'Looking for your Pendant...';
        notifyListeners();
        final deadline = DateTime.now().add(const Duration(seconds: 60));
        while (_transport.state != TransportState.connected) {
          if (DateTime.now().isAfter(deadline)) {
            status = 'Could not find the Pendant';
            lastResult = 'Keep the Pendant close to the phone, tap it once, and try again.';
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
        status = 'Downloading recordings...';
        notifyListeners();
        final deviceId = await PendantIdStore(File('${_docs.path}/pendant_id.txt')).read() ?? 'phone';
        final engine = SyncEngine(
          transport: _transport,
          log: logger.log,
          seen: _seen,
          persist: (recs) async {
            for (final r in recs) {
              await pending.save(r, 'phone-$deviceId');
            }
          },
        );
        final report = await engine.sync();
        _reportEncryption(report);
        final newCount = report.recordings.length;
        lastSyncAt = DateTime.now();
        if (settings.configured) {
          status = 'Uploading to the cloud...';
          notifyListeners();
          final up = await Uploader(settings: settings, store: pending, log: logger.log).run();
          lastResult = 'Found $newCount new recording(s). Cloud: $up'
              '${up.error != null ? '\n${up.error}' : ''}'
              '${report.interrupted ? '\nThe connection dropped; tap Sync again to continue.' : ''}';
        } else {
          lastResult = 'Found $newCount new recording(s), saved on this phone. '
              'Add the server address in Settings to upload them.';
        }
        status = _transport.state == TransportState.connected ? 'Connected to your Pendant' : 'Done';
        dataVersion++;
      } catch (e) {
        logger.log('Sync failed: $e');
        status = 'Sync did not finish';
        lastResult = '$e';
      }
    });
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
