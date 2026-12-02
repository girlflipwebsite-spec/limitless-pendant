import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'pendant_transport.dart';

/// One recorded notification: `{"t_ms": <ms since sync start>, "hex": "..."}`.
class ReplayEvent {
  const ReplayEvent(this.tMs, this.bytes);
  final int tMs;
  final Uint8List bytes;
}

/// Parses a `notifications.jsonl` fixture (one JSON object per line).
List<ReplayEvent> parseNotificationsJsonl(String text) {
  final events = <ReplayEvent>[];
  var lineNo = 0;
  for (final raw in const LineSplitter().convert(text)) {
    lineNo++;
    final line = raw.trim();
    if (line.isEmpty) continue;
    final obj = jsonDecode(line);
    if (obj is! Map || obj['hex'] is! String) {
      throw FormatException('notifications.jsonl line $lineNo: expected {"t_ms", "hex"}');
    }
    events.add(ReplayEvent((obj['t_ms'] as num?)?.toInt() ?? 0, _fromHex(obj['hex'] as String)));
  }
  // File order is kept as-is: a capture is already chronological, and Dart's
  // List.sort is not stable, so sorting could reorder same-millisecond events.
  return events;
}

Uint8List _fromHex(String hex) {
  if (hex.length.isOdd) throw const FormatException('odd-length hex');
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

/// Replays a captured fixture through the same notification path the real
/// transport uses, so the whole protocol + sync flow can run with no Pendant.
///
/// The timeline starts when the first command is written (t_ms = 0 is "sync
/// start" in the capture). [speed] scales time: 1 = real time, 10 = ten times
/// faster, 0 (or less) = no delays at all.
class ReplayTransport implements PendantTransport {
  ReplayTransport(this.events, {this.speed = 0});

  final List<ReplayEvent> events;
  final double speed;

  /// Every command written, in order (for tests: assert only allowed ones).
  final List<Uint8List> written = [];

  final _notif = StreamController<Uint8List>.broadcast();
  final _states = StreamController<TransportState>.broadcast();
  TransportState _state = TransportState.disconnected;
  bool _started = false;
  bool _disposed = false;

  @override
  Stream<Uint8List> get notifications => _notif.stream;
  @override
  Stream<TransportState> get connectionState => _states.stream;
  @override
  TransportState get state => _state;
  @override
  int? get mtu => 498;

  void _set(TransportState s) {
    _state = s;
    if (!_states.isClosed) _states.add(s);
  }

  @override
  Future<void> connect() async => _set(TransportState.connected);

  @override
  Future<void> disconnect() async => _set(TransportState.disconnected);

  @override
  Future<void> write(Uint8List data) async {
    if (_state != TransportState.connected) {
      throw StateError('ReplayTransport.write while not connected');
    }
    written.add(Uint8List.fromList(data));
    if (!_started) {
      _started = true;
      unawaited(_play());
    }
  }

  Future<void> _play() async {
    final clock = Stopwatch()..start();
    for (final e in events) {
      if (_disposed) return;
      if (speed > 0) {
        final waitUs = (e.tMs * 1000 / speed).round() - clock.elapsedMicroseconds;
        if (waitUs > 0) await Future<void>.delayed(Duration(microseconds: waitUs));
      } else {
        // No delay, but still yield so listeners and timers get a turn.
        await Future<void>.delayed(Duration.zero);
      }
      if (_disposed) return;
      _notif.add(e.bytes);
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _notif.close();
    await _states.close();
  }
}
