import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'pendant_transport.dart';

// Pendant GATT layout (CLAUDE.md Section 7 / pendant/config.py).
final Guid _serviceUuid = Guid('632de001-604c-446b-a80f-7963e950f3fb');
final Guid _controlUuid = Guid('632de002-604c-446b-a80f-7963e950f3fb'); // phone -> Pendant
final Guid _notifyUuid = Guid('632de003-604c-446b-a80f-7963e950f3fb'); // Pendant -> phone

const int preferredMtu = 498; // matches the official app and the Mac tool
const Duration _scanTimeout = Duration(seconds: 15);
const Duration _androidConnectTimeout = Duration(seconds: 20);

/// Remembers which peripheral is "the Pendant" across launches, so a restart
/// (or an iOS background relaunch) can reconnect without scanning.
class PendantIdStore {
  PendantIdStore(this.file);
  final File file;

  Future<String?> read() async {
    try {
      if (!await file.exists()) return null;
      final s = (await file.readAsString()).trim();
      return s.isEmpty ? null : s;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String id) => file.writeAsString(id, flush: true);

  Future<void> clear() async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}

/// `flutter_blue_plus` implementation of [PendantTransport]. This is the ONLY
/// file in the app that imports flutter_blue_plus.
class BleTransport implements PendantTransport {
  BleTransport({required this.log, required this.idStore});

  final void Function(String) log;
  final PendantIdStore idStore;

  final _notif = StreamController<Uint8List>.broadcast();
  final _states = StreamController<TransportState>.broadcast();

  TransportState _state = TransportState.disconnected;
  int? _mtu;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _control;
  StreamSubscription<BluetoothConnectionState>? _connSub;
  StreamSubscription<List<int>>? _valueSub;
  Completer<void>? _linkReady;
  bool _settingUp = false;

  @override
  Stream<Uint8List> get notifications => _notif.stream;
  @override
  Stream<TransportState> get connectionState => _states.stream;
  @override
  TransportState get state => _state;
  @override
  int? get mtu => _mtu;

  void _set(TransportState s) {
    if (_state == s) return;
    _state = s;
    if (!_states.isClosed) _states.add(s);
  }

  /// Call once at startup. On iOS this opts in to CoreBluetooth state
  /// restoration (restore identifier "flutterBluePlusRestoreIdentifier",
  /// fixed by the plugin), so iOS can relaunch the app for the Pendant.
  Future<void> init() async {
    await FlutterBluePlus.setOptions(restoreState: true);
  }

  @override
  Future<void> connect() async {
    if (_state != TransportState.disconnected) return;
    _set(TransportState.connecting);
    try {
      final device = _device ??= await _resolveDevice();
      _listen(device);
      final ready = _linkReady = Completer<void>();

      if (Platform.isIOS) {
        // CoreBluetooth connect requests never time out: this stays pending
        // until the Pendant is in range, and iOS can complete it in the
        // background. autoConnect also makes the plugin re-issue it after a
        // drop.
        await device.connect(autoConnect: true, mtu: null);
        await ready.future; // no timeout, on purpose
      } else {
        await device.connect(
          timeout: _androidConnectTimeout,
          mtu: preferredMtu, // requested right after connecting
          autoConnect: false,
        );
        await ready.future.timeout(const Duration(seconds: 30));
      }
    } catch (e) {
      await _teardown();
      _set(TransportState.disconnected);
      rethrow;
    }
  }

  void _listen(BluetoothDevice device) {
    _connSub ??= device.connectionState.listen((s) async {
      if (s == BluetoothConnectionState.connected) {
        if (_settingUp || _state == TransportState.connected) return;
        _settingUp = true;
        try {
          await _setupLink(device);
          _set(TransportState.connected);
          _linkReady?.complete();
        } catch (e) {
          log('Link setup failed: $e');
          if (_linkReady?.isCompleted == false) _linkReady?.completeError(e);
        } finally {
          _settingUp = false;
        }
      } else if (s == BluetoothConnectionState.disconnected) {
        // While "connecting" (including an iOS request that is simply still
        // pending) a disconnected event is just the initial state.
        if (_state == TransportState.connected) {
          await _teardown();
          _set(TransportState.disconnected);
        }
      }
    });
  }

  Future<void> _setupLink(BluetoothDevice device) async {
    final services = await device.discoverServices();
    final service = services.firstWhere(
      (s) => s.uuid == _serviceUuid,
      orElse: () => throw StateError('Pendant service 632de001 not found on device'),
    );
    final control = service.characteristics.firstWhere(
      (c) => c.uuid == _controlUuid,
      orElse: () => throw StateError('Control characteristic 632de002 not found'),
    );
    final notify = service.characteristics.firstWhere(
      (c) => c.uuid == _notifyUuid,
      orElse: () => throw StateError('Notify characteristic 632de003 not found'),
    );

    _mtu = device.mtuNow;
    _control = control;

    await _valueSub?.cancel();
    _valueSub = notify.onValueReceived.listen((v) => _notif.add(Uint8List.fromList(v)));
    device.cancelWhenDisconnected(_valueSub!);
    await notify.setNotifyValue(true);
  }

  Future<void> _teardown() async {
    await _valueSub?.cancel();
    _valueSub = null;
    _control = null;
    _mtu = null;
  }

  /// Clears the remembered Pendant so the next connect scans again.
  Future<void> forgetPendant() => idStore.clear();

  /// Finds the Pendant: a previously saved id, else a scan for a device that
  /// advertises the Pendant service or has "pendant" in its name.
  Future<BluetoothDevice> _resolveDevice() async {
    final saved = await idStore.read();
    if (saved != null) {
      log('Using saved Pendant from a previous scan (id $saved)');
      return BluetoothDevice.fromId(saved);
    }

    log('Scanning for the Pendant (up to ${_scanTimeout.inSeconds}s)...');
    final found = Completer<ScanResult>();
    final seenIds = <String>{};
    final sub = FlutterBluePlus.onScanResults.listen((results) {
      for (final r in results) {
        final name = r.advertisementData.advName.isNotEmpty
            ? r.advertisementData.advName
            : r.device.platformName;
        final looksLikePendant = r.advertisementData.serviceUuids.contains(_serviceUuid) ||
            name.toLowerCase().contains('pendant');
        if (looksLikePendant && seenIds.add(r.device.remoteId.str)) {
          log('Scan saw Pendant-like device "$name" id ${r.device.remoteId.str} (RSSI ${r.rssi})');
        }
        final hasService = r.advertisementData.serviceUuids.contains(_serviceUuid);
        if ((hasService || name.toLowerCase().contains('pendant')) && !found.isCompleted) {
          found.complete(r);
        }
      }
    });
    try {
      await FlutterBluePlus.startScan(timeout: _scanTimeout);
      final r = await found.future.timeout(
        _scanTimeout + const Duration(seconds: 2),
        onTimeout: () => throw StateError(
          'Pendant not found. Make sure it is charged and awake (tap it) and '
          'that no other app or phone is connected to it: it can only talk to '
          'one device at a time.',
        ),
      );
      await idStore.write(r.device.remoteId.str);
      final name = r.advertisementData.advName.isNotEmpty
          ? r.advertisementData.advName
          : r.device.platformName;
      log('Found Pendant "$name" (RSSI ${r.rssi}); saved for next time');
      return r.device;
    } finally {
      await sub.cancel();
      await FlutterBluePlus.stopScan();
    }
  }

  @override
  Future<void> write(Uint8List data) async {
    final control = _control;
    if (control == null || _state != TransportState.connected) {
      throw StateError('write while not connected');
    }
    // MUST be write-with-response (CLAUDE.md Section 12 / Section 7.2).
    await control.write(data, withoutResponse: false);
  }

  @override
  Future<void> disconnect() async {
    await _device?.disconnect();
    await _teardown();
    _set(TransportState.disconnected);
  }

  @override
  Future<void> dispose() async {
    await _connSub?.cancel();
    await _teardown();
    await _notif.close();
    await _states.close();
  }
}
