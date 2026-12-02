import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spike/ble/connection_supervisor.dart';
import 'package:spike/ble/pendant_transport.dart';

class FakeTransport implements PendantTransport {
  FakeTransport(this.failuresBeforeSuccess);
  int failuresBeforeSuccess;
  int connectCalls = 0;
  final _states = StreamController<TransportState>.broadcast();
  TransportState _state = TransportState.disconnected;

  @override
  Stream<Uint8List> get notifications => const Stream.empty();
  @override
  Stream<TransportState> get connectionState => _states.stream;
  @override
  TransportState get state => _state;
  @override
  int? get mtu => 498;

  @override
  Future<void> connect() async {
    connectCalls++;
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess--;
      throw StateError('simulated failure');
    }
    _state = TransportState.connected;
    _states.add(_state);
  }

  void drop() {
    _state = TransportState.disconnected;
    _states.add(_state);
  }

  @override
  Future<void> disconnect() async {
    _state = TransportState.disconnected;
    _states.add(_state);
  }

  @override
  Future<void> write(Uint8List data) async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  test('backoff doubles from 1 s and is capped at 60 s', () {
    expect(
      [for (var i = 0; i < 10; i++) reconnectBackoff(i).inSeconds],
      [1, 2, 4, 8, 16, 32, 60, 60, 60, 60],
    );
  });

  test('retries with exponential backoff until connected', () async {
    final t = FakeTransport(4);
    final waits = <Duration>[];
    final logs = <String>[];
    final s = ConnectionSupervisor(t, logs.add, delay: (d) async {
      waits.add(d);
      await Future<void>.delayed(Duration.zero);
    });
    s.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(t.state, TransportState.connected);
    expect(waits.map((d) => d.inSeconds), [1, 2, 4, 8]);
    expect(logs.where((l) => RegExp(r'^(Re)?[Cc]onnect attempt \d+$').hasMatch(l)).length, 5);
    await s.stop();
  });

  test('reconnects after a drop and restarts the backoff at 1 s', () async {
    final t = FakeTransport(0);
    final waits = <Duration>[];
    final logs = <String>[];
    final s = ConnectionSupervisor(t, logs.add, delay: (d) async {
      waits.add(d);
      await Future<void>.delayed(Duration.zero);
    });
    s.start();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(t.state, TransportState.connected);

    t.failuresBeforeSuccess = 2;
    t.drop();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(t.state, TransportState.connected);
    expect(waits.map((d) => d.inSeconds), [1, 2]);
    expect(logs.any((l) => l.contains('Disconnected from Pendant')), isTrue);
    expect(logs.any((l) => l.startsWith('Reconnect attempt')), isTrue);
    await s.stop();
  });

  test('stop() ends the loop and does not keep reconnecting', () async {
    final t = FakeTransport(1000);
    final s = ConnectionSupervisor(t, (_) {}, delay: (d) => Future<void>.delayed(const Duration(milliseconds: 1)));
    s.start();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await s.stop();
    final calls = t.connectCalls;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(t.connectCalls, calls);
    expect(s.isRunning, isFalse);
  });
}
