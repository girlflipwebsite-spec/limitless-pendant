import 'dart:typed_data';

import '../gen/pendant.pb.dart';

/// Wraps a serialized protobuf payload in the BLE envelope (phone -> Pendant).
///
/// Mirrors `PendantProtocol.create_ble_message` in pendant/protocol.py: we
/// only ever send single-fragment messages (commands are tiny).
Uint8List buildEnvelope({required int index, required List<int> payload}) {
  // Proto3 default values (0) are deliberately NOT set: Dart's protobuf would
  // otherwise serialize them explicitly ("08 00 10 00"), while the Mac tool's
  // Python omits them. Valid either way, but the Python bytes are the ones
  // verified on real hardware, so ours must be byte-identical (see the golden
  // test in test/protocol_test.dart).
  final msg = BLEMessageFromNativeToPendant(numFragments: 1, payload: payload);
  if (index != 0) msg.index = index;
  return msg.writeToBuffer();
}

/// Reassembles fragmented Pendant -> phone notifications.
///
/// Mirrors `PendantProtocol.parse_ble_message`: [add] returns the complete
/// inner payload once every fragment of a message has arrived, or null while
/// still waiting. Fragments are keyed by the envelope `index`.
class FragmentReassembler {
  final Map<int, List<Uint8List?>> _pending = {};

  /// Number of messages that have started but are not yet complete.
  int get pendingMessages => _pending.length;

  void clear() => _pending.clear();

  /// Throws [FormatException] for a malformed envelope (bad protobuf, or a
  /// fragment number outside the declared range). Callers log and carry on.
  Uint8List? add(List<int> data) {
    final BLEMessageFromPendantToNative msg;
    try {
      msg = BLEMessageFromPendantToNative.fromBuffer(data);
    } catch (e) {
      throw FormatException('bad BLE envelope: $e');
    }

    if (msg.numFragments == 1) {
      return Uint8List.fromList(msg.payload);
    }
    if (msg.numFragments < 1 ||
        msg.bleFragmentSeq < 0 ||
        msg.bleFragmentSeq >= msg.numFragments) {
      throw FormatException(
        'bad fragment numbering: seq=${msg.bleFragmentSeq} of ${msg.numFragments}',
      );
    }

    final fragments = _pending.putIfAbsent(
      msg.index,
      () => List<Uint8List?>.filled(msg.numFragments, null),
    );
    if (fragments.length != msg.numFragments) {
      // Same index reused with a different fragment count: start over.
      _pending.remove(msg.index);
      throw FormatException(
        'fragment count changed mid-message (index ${msg.index})',
      );
    }
    fragments[msg.bleFragmentSeq] = Uint8List.fromList(msg.payload);

    if (fragments.every((f) => f != null)) {
      final builder = BytesBuilder(copy: false);
      for (final f in fragments) {
        builder.add(f!);
      }
      _pending.remove(msg.index);
      return builder.takeBytes();
    }
    return null;
  }
}
