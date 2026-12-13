import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../protocol/responses.dart';

/// Same constant as `MIN_VALID_TIMESTAMP_MS` in pendant/config.py
/// (2020-01-01 UTC). Earlier values mean the device clock was never set.
const int minValidTimestampMs = 1577836800000;

/// Identifies one flash page: (session, run, seq).
class PageKey {
  const PageKey(this.session, this.run, this.seq);
  final int session;
  final int run;
  final int seq;

  String get id => '$session:$run:$seq';

  @override
  bool operator ==(Object other) =>
      other is PageKey && other.session == session && other.run == run && other.seq == seq;
  @override
  int get hashCode => Object.hash(session, run, seq);
  @override
  String toString() => id;
}

class DownloadedPage {
  DownloadedPage({
    required this.key,
    required this.index,
    required this.audio,
  });
  final PageKey key;
  final int index;
  final FlashPageAudio audio;
}

/// What a finished recording looks like. The JSON keys are also the keys of
/// expected.json in a fixture folder.
class RecordingSummary {
  RecordingSummary({
    required this.session,
    required this.run,
    required this.firstAbsoluteTimestampMs,
    required this.pageCount,
    required this.opusBytes,
    required this.encryptedBytes,
    required this.sha256,
    this.opusData,
    this.pageSeqs = const [],
  });

  final int session;
  final int run;
  final int firstAbsoluteTimestampMs; // 0 when the device clock was unset
  final int pageCount;
  final int opusBytes;
  final int encryptedBytes;
  final String sha256;

  /// The audio itself and the page seqs, kept so the app can save and upload
  /// the recording. Not part of expected.json.
  final Uint8List? opusData;
  final List<int> pageSeqs;

  Map<String, Object?> toJson() => {
        'session': session,
        'run': run,
        'first_absolute_timestamp_ms': firstAbsoluteTimestampMs,
        'page_count': pageCount,
        'opus_bytes': opusBytes,
        'encrypted_bytes': encryptedBytes,
        'sha256': sha256,
      };
}

/// Groups consecutive pages sharing (session, run) into recordings.
/// Mirrors `RecordingAssembler` / `Recording` in pendant/audio_store.py.
class RecordingAssembler {
  final List<RecordingSummary> completed = [];

  int? _session;
  int? _run;
  final BytesBuilder _opus = BytesBuilder(copy: false);
  int _encrypted = 0;
  int _pages = 0;
  int _firstTs = 0;
  List<int> _seqs = [];

  void addPage(DownloadedPage page) {
    if (_pages > 0 && (_session != page.key.session || _run != page.key.run)) {
      _flush();
    }
    if (_pages == 0) {
      _session = page.key.session;
      _run = page.key.run;
      // Only the FIRST page's timestamp counts, exactly like the Mac tool.
      if (page.audio.absoluteTimestampMs > minValidTimestampMs) {
        _firstTs = page.audio.absoluteTimestampMs;
      }
    }
    _seqs.add(page.key.seq);
    _opus.add(page.audio.opusData);
    _encrypted += page.audio.encryptedBytes;
    _pages++;
  }

  void _flush() {
    if (_pages > 0) {
      final bytes = _opus.takeBytes();
      completed.add(RecordingSummary(
        session: _session!,
        run: _run!,
        firstAbsoluteTimestampMs: _firstTs,
        pageCount: _pages,
        opusBytes: bytes.length,
        encryptedBytes: _encrypted,
        sha256: sha256.convert(bytes).toString(),
        opusData: Uint8List.fromList(bytes),
        pageSeqs: _seqs,
      ));
    }
    _session = null;
    _run = null;
    _encrypted = 0;
    _pages = 0;
    _firstTs = 0;
    _seqs = [];
  }

  List<RecordingSummary> finish() {
    _flush();
    return completed;
  }
}
