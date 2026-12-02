import 'dart:typed_data';

enum TransportState { disconnected, connecting, connected }

/// ALL Bluetooth access goes through this interface so a native
/// implementation (or a fake) can replace the `flutter_blue_plus` one later.
/// Nothing outside lib/ble/ may import flutter_blue_plus.
abstract class PendantTransport {
  /// Raw notifications from the Pendant data characteristic (one BLE
  /// envelope per event, exactly as received, still fragmented).
  Stream<Uint8List> get notifications;

  /// Emits on every change. Not replayed to late listeners: read [state].
  Stream<TransportState> get connectionState;

  TransportState get state;

  /// Negotiated MTU if known (the app asks for 498).
  int? get mtu;

  /// Connects and returns once the link is usable (notifications enabled).
  /// On iOS this request never times out: it completes when the Pendant is
  /// in range, so iOS can reconnect in the background. Throws on failure.
  Future<void> connect();

  Future<void> disconnect();

  /// Writes one enveloped command to the Control characteristic.
  /// Implementations MUST use write-WITH-response (confirmed on real
  /// hardware: write-without-response is silently never processed).
  Future<void> write(Uint8List data);

  Future<void> dispose();
}
