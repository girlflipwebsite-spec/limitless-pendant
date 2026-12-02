import 'dart:typed_data';

import '../gen/pendant.pb.dart';

/// Parses a reassembled payload into a [PendantAllMsg].
PendantAllMsg parseResponse(List<int> payload) =>
    PendantAllMsg.fromBuffer(payload);

/// Audio pulled out of one FlashPage. Never decrypts anything: if the
/// encrypted field is populated that is only *reported* (see CLAUDE.md
/// Section 7.4), exactly like `extract_audio_from_flash_page` in
/// pendant/protocol.py.
class FlashPageAudio {
  FlashPageAudio({
    required this.absoluteTimestampMs,
    required this.bootUptimeMs,
    required this.opusData,
    required this.encryptedBytes,
    required this.chunkCount,
  });

  final int absoluteTimestampMs;
  final int bootUptimeMs;

  /// Concatenated plaintext `codec_beamforming_data` (+ manual beamforming).
  final Uint8List opusData;

  /// Total ciphertext bytes in `encrypted_codec_beamforming_data`.
  final int encryptedBytes;
  final int chunkCount;

  bool get isEncrypted => encryptedBytes > 0;
  bool get hasPlaintextAudio => opusData.isNotEmpty;
}

FlashPageAudio extractAudioFromFlashPage(List<int> data) {
  final page = FlashPage.fromBuffer(data);
  final opus = BytesBuilder(copy: false);
  var encrypted = 0;
  var chunks = 0;

  for (final chunk in page.chunks) {
    if (!chunk.hasAudioData()) continue;
    final audio = chunk.audioData;
    chunks++;
    if (audio.codecBeamformingData.isNotEmpty) {
      opus.add(audio.codecBeamformingData);
    }
    if (audio.codecManualBeamformingData.isNotEmpty) {
      opus.add(audio.codecManualBeamformingData);
    }
    if (audio.hasEncryptedCodecBeamformingData()) {
      encrypted += audio.encryptedCodecBeamformingData.ciphertext.length;
    }
  }

  return FlashPageAudio(
    absoluteTimestampMs: page.absoluteTimestampMs.toInt(),
    bootUptimeMs: page.bootUptimeMs.toInt(),
    opusData: opus.takeBytes(),
    encryptedBytes: encrypted,
    chunkCount: chunks,
  );
}
