import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Android only: a foreground service with a persistent notification keeps
/// the process (and so the BLE connection and reconnect loop) alive while the
/// app is in the background. No-ops on iOS, where `bluetooth-central` plus
/// CoreBluetooth state restoration does this job.
class AndroidKeepAlive {
  bool _initialised = false;

  void _init() {
    if (_initialised) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'rememo_spike_ble',
        channelName: 'Pendant connection',
        channelDescription: 'Keeps the Pendant connection alive in the background.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
    _initialised = true;
  }

  /// Returns a short status string for the log.
  Future<String> start() async {
    if (!Platform.isAndroid) return 'not Android, skipped';
    _init();
    final perm = await FlutterForegroundTask.checkNotificationPermission();
    if (perm != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
    if (await FlutterForegroundTask.isRunningService) return 'already running';
    final result = await FlutterForegroundTask.startService(
      serviceTypes: [ForegroundServiceTypes.connectedDevice],
      notificationTitle: 'Rememo BLE spike',
      notificationText: 'Keeping the Pendant connected',
    );
    return result is ServiceRequestSuccess ? 'started' : 'FAILED: $result';
  }

  Future<void> updateText(String text) async {
    if (!Platform.isAndroid || !await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.updateService(notificationText: text);
  }
}
