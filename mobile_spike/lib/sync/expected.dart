import 'sync_engine.dart';

/// Compares a sync report with a fixture's expected.json and returns a list of
/// human-readable differences (empty means identical).
///
/// expected.json is either a list of recordings or an object with a
/// "recordings" list. Per recording we check session, run,
/// first_absolute_timestamp_ms, page count, opus byte length and sha256. A few
/// alternative key names are accepted because the real capture's expected.json
/// is produced by a different tool (prompt 02a).
List<String> compareWithExpected(SyncReport report, Object? expectedJson) {
  final diffs = <String>[];
  final List<dynamic> expected;
  Map<dynamic, dynamic>? top;
  if (expectedJson is List) {
    expected = expectedJson;
  } else if (expectedJson is Map && expectedJson['recordings'] is List) {
    top = expectedJson;
    expected = expectedJson['recordings'] as List;
  } else {
    return ['expected.json: unrecognised shape'];
  }

  if (top != null) {
    for (final entry in {
      'pages_received': report.pagesReceived,
      'pages_new': report.pagesNew,
      'pages_already_seen': report.pagesAlreadySeen,
    }.entries) {
      if (top.containsKey(entry.key) && top[entry.key] != entry.value) {
        diffs.add('${entry.key}: expected ${top[entry.key]}, got ${entry.value}');
      }
    }
  }

  if (expected.length != report.recordings.length) {
    diffs.add('recording count: expected ${expected.length}, got ${report.recordings.length}');
  }
  final n = expected.length < report.recordings.length ? expected.length : report.recordings.length;
  for (var i = 0; i < n; i++) {
    final e = expected[i] as Map;
    final got = report.recordings[i];
    void check(String label, List<String> keys, Object actual) {
      final key = keys.firstWhere(e.containsKey, orElse: () => '');
      if (key.isEmpty) return; // field not present in this expected.json
      if ('${e[key]}' != '$actual') {
        diffs.add('recording $i $label: expected ${e[key]}, got $actual');
      }
    }

    check('session', ['session'], got.session);
    check('run', ['run'], got.run);
    check('first timestamp', ['first_absolute_timestamp_ms', 'recording_start_ms'], got.firstAbsoluteTimestampMs);
    check('page count', ['page_count', 'pages'], got.pageCount);
    check('opus bytes', ['opus_bytes', 'opus_byte_length', 'byte_length'], got.opusBytes);
    check('sha256', ['sha256'], got.sha256);
  }
  return diffs;
}
