import 'dart:convert';
import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spike/gen/pendant.pb.dart';
import 'package:spike/protocol/commands.dart';
import 'package:spike/protocol/envelope.dart';
import 'package:spike/protocol/responses.dart';

String hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

/// A Pendant -> phone envelope, like make_fragment() in tests/test_protocol.py.
Uint8List fragmentOf(int index, int seq, int num, List<int> chunk) =>
    BLEMessageFromPendantToNative(
      index: index,
      bleFragmentSeq: seq,
      numFragments: num,
      payload: chunk,
    ).writeToBuffer();

void main() {
  group('envelope', () {
    test('an allowed command round-trips through the BLE envelope', () {
      // Port of test_allowed_command_round_trips_through_ble_envelope.
      final wire = CommandBuilder().create('get_device_status');

      final envelope = BLEMessageFromNativeToPendant.fromBuffer(wire);
      expect(envelope.numFragments, 1);

      final inner = ServerCommandMsg.fromBuffer(envelope.payload);
      expect(inner.whichContent(), ServerCommandMsg_Content.getDeviceStatus);
    });

    test('fragments are reassembled once all have arrived', () {
      // Port of test_parse_ble_message_reassembles_fragments (same bytes).
      final payload = utf8.encode('hello pendant, this is a fragmented payload');
      final mid = payload.length ~/ 2;
      final r = FragmentReassembler();

      expect(r.add(fragmentOf(7, 0, 2, payload.sublist(0, mid))), isNull);
      expect(r.pendingMessages, 1);
      expect(r.add(fragmentOf(7, 1, 2, payload.sublist(mid))), payload);
      expect(r.pendingMessages, 0);
    });

    test('fragments may arrive out of order', () {
      final payload = List<int>.generate(30, (i) => i);
      final r = FragmentReassembler();
      expect(r.add(fragmentOf(3, 2, 3, payload.sublist(20))), isNull);
      expect(r.add(fragmentOf(3, 0, 3, payload.sublist(0, 10))), isNull);
      expect(r.add(fragmentOf(3, 1, 3, payload.sublist(10, 20))), payload);
    });

    test('interleaved messages are kept apart by index', () {
      final r = FragmentReassembler();
      expect(r.add(fragmentOf(1, 0, 2, [1, 2])), isNull);
      expect(r.add(fragmentOf(2, 0, 2, [9, 9])), isNull);
      expect(r.add(fragmentOf(1, 1, 2, [3])), [1, 2, 3]);
      expect(r.add(fragmentOf(2, 1, 2, [8])), [9, 9, 8]);
    });

    test('a single-fragment message is returned immediately', () {
      expect(FragmentReassembler().add(fragmentOf(0, 0, 1, [5, 6])), [5, 6]);
    });

    test('malformed envelopes throw FormatException instead of corrupting state', () {
      final r = FragmentReassembler();
      expect(() => r.add([0xff, 0xff, 0xff]), throwsFormatException);
      expect(() => r.add(fragmentOf(1, 5, 2, [1])), throwsFormatException);
      expect(r.pendingMessages, 0);
    });
  });

  group('command allowlist (CLAUDE.md Section 4)', () {
    test('exactly the four read-safe commands are allowed', () {
      expect(allowedCommands, {
        'get_device_info',
        'get_device_status',
        'set_current_time',
        'download_flash_pages',
      });
    });

    test('everything else is refused, including the dangerous ones', () {
      final b = CommandBuilder();
      for (final bad in [
        'factory_reset_pendant',
        'clear_pendant_storage',
        'reset_device',
        'unpair_bluetooth',
        'set_ble_pair',
        'delete_flash_page',
        'prepare_for_firmware_update',
        'set_audio_encryption_server_public_key',
        'set_device_name',
        '',
      ]) {
        expect(() => b.create(bad), throwsArgumentError, reason: bad);
      }
    });

    test('a refused command does not consume a message index', () {
      final b = CommandBuilder();
      expect(() => b.create('factory_reset_pendant'), throwsArgumentError);
      // First real command must still be message index 0, request id 1.
      final env = BLEMessageFromNativeToPendant.fromBuffer(b.create('get_device_info'));
      expect(env.index, 0);
      expect(ServerCommandMsg.fromBuffer(env.payload).requestData.requestId, 1);
    });

    test('download is always batch mode, never real-time', () {
      final env = BLEMessageFromNativeToPendant.fromBuffer(
          CommandBuilder().create('download_flash_pages'));
      final dl = ServerCommandMsg.fromBuffer(env.payload).downloadFlashPages;
      expect(dl.batchModeEnabled, isTrue);
      expect(dl.realTimeModeEnabled, isFalse);
    });

    test('wire bytes are identical to the Mac tool (Python) output', () {
      // Golden values printed by pendant.protocol.PendantProtocol.create_command
      // for the same four commands in the same order.
      final b = CommandBuilder();
      expect(hex(b.create('set_current_time', timestampMs: 1800000000000)),
          '1801220e32070880a0f1c2b134f201020801');
      expect(hex(b.create('get_device_status')), '080118012208aa0100f201020802');
      expect(hex(b.create('get_device_info')), '0802180122077200f201020803');
      expect(hex(b.create('download_flash_pages')), '08031801220942020801f201020804');
    });
  });

  group('responses', () {
    test('device_status parses storage and recording state', () {
      // Port of test_parse_response_device_status.
      final msg = PendantAllMsg(
        deviceStatus: DeviceStatus(
          storageState: StorageState(totalCapturePages: 100, freeCapturePages: 25),
          recordingStatus: DeviceRecordingStatus(
              recordingState: RecordingState.RECORDING_STATE_RECORDING),
        ),
      );
      final parsed = parseResponse(msg.writeToBuffer());
      expect(parsed.whichContent(), PendantAllMsg_Content.deviceStatus);
      expect(parsed.deviceStatus.storageState.totalCapturePages, 100);
      expect(parsed.deviceStatus.recordingStatus.recordingState,
          RecordingState.RECORDING_STATE_RECORDING);
    });

    test('plaintext audio is extracted and not flagged as encrypted', () {
      // Port of test_extract_audio_reports_plaintext.
      final page = FlashPage(
        absoluteTimestampMs: Int64(1700000000000),
        chunks: [
          Chunk(
            timeOffsetMs: 20,
            audioData: PendantAudioData(codecBeamformingData: List.filled(40, 0xb8)),
          ),
        ],
      );
      final r = extractAudioFromFlashPage(page.writeToBuffer());
      expect(r.hasPlaintextAudio, isTrue);
      expect(r.isEncrypted, isFalse);
      expect(r.opusData, List.filled(40, 0xb8));
      expect(r.absoluteTimestampMs, 1700000000000);
    });

    test('encrypted audio is reported, never decrypted', () {
      // Port of test_extract_audio_reports_encryption.
      final page = FlashPage(chunks: [
        Chunk(
          audioData: PendantAudioData(
            encryptedCodecBeamformingData: EncryptedBytes(
              ciphertext: List.filled(16, 0),
              nonce: List.filled(12, 0),
              tag: List.filled(16, 0),
            ),
          ),
        ),
      ]);
      final r = extractAudioFromFlashPage(page.writeToBuffer());
      expect(r.isEncrypted, isTrue);
      expect(r.hasPlaintextAudio, isFalse);
      expect(r.encryptedBytes, 16);
    });
  });
}
