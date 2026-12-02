import 'dart:async';
import 'dart:math';

import 'pendant_transport.dart';

/// Exponential backoff for reconnect attempts: 1, 2, 4, 8, 16, 32, then 60 s
/// (capped). [attempt] counts failed attempts so far, starting at 0.
Duration reconnectBackoff(int attempt) {
  final seconds = min(60, 1 << min(attempt, 6)); // 1<<6 = 64 -> capped to 60
  return Duration(seconds: seconds);
}

/// Keeps the Pendant connected: connects, and whenever the link drops or a
/// connect attempt fails, tries again with exponential backoff (cap 60 s).
/// Every connect, disconnect and attempt is reported through [log].
///
/// On iOS the transport's connect() never times out (it completes when the
/// Pendant comes back in range), so the loop simply re-issues it after each
/// drop; on Android a failed attempt is retried with the backoff below.
class ConnectionSupervisor {
  ConnectionSupervisor(
    this.transport,
    this.log, {
    this.delay = _realDelay,
  });

  final PendantTransport transport;
  final void Function(String) log;
  /// Injected so tests can run the backoff without waiting.
  final Future<void> Function(Duration) delay;

  bool _running = false;
  int _attempts = 0;
  int _reconnects = 0;

  bool get isRunning => _running;

  static Future<void> _realDelay(Duration d) => Future<void>.delayed(d);

  /// Starts supervising. Safe to call again; it does nothing if running.
  void start() {
    if (_running) return;
    _running = true;
    unawaited(_loop());
  }

  Future<void> stop() async {
    _running = false;
    await transport.disconnect();
  }

  Future<void> _loop() async {
    var first = true;
    while (_running) {
      if (transport.state == TransportState.connected) {
        await _waitForDisconnect();
        if (!_running) break;
        log('Disconnected from Pendant');
        first = false;
        continue;
      }

      final n = ++_attempts;
      log(first
          ? 'Connect attempt $n'
          : 'Reconnect attempt $n (reconnect #${_reconnects + 1})');
      try {
        await transport.connect();
        if (transport.state == TransportState.connected) {
          if (!first) _reconnects++;
          log('Connected to Pendant (MTU ${transport.mtu ?? "unknown"}, after $n attempt${n == 1 ? "" : "s"})');
          _attempts = 0;
          first = false;
          continue;
        }
      } catch (e) {
        log('Connect attempt $n failed: $e');
      }
      if (!_running) break;
      final wait = reconnectBackoff(_attempts - 1);
      log('Retrying in ${wait.inSeconds}s');
      await delay(wait);
    }
  }

  Future<void> _waitForDisconnect() async {
    if (transport.state != TransportState.connected) return;
    await transport.connectionState
        .firstWhere((s) => s == TransportState.disconnected)
        .catchError((_) => TransportState.disconnected);
  }
}
