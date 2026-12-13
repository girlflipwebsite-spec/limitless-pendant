import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../sync/recordings.dart';
import 'settings.dart';

/// Recordings waiting for upload live on disk (opus + json) until the server
/// has confirmed them, so nothing is lost if the app is closed or offline.
class PendingStore {
  PendingStore(this.dir);
  final Directory dir;

  Future<void> save(RecordingSummary r, String deviceId) async {
    final bytes = r.opusData;
    if (bytes == null || bytes.isEmpty || r.firstAbsoluteTimestampMs <= 0) return;
    await dir.create(recursive: true);
    final stem = '${r.session}_${r.run}_${r.firstAbsoluteTimestampMs}';
    await File('${dir.path}/$stem.opus').writeAsBytes(bytes, flush: true);
    // The json is written last: a recording only counts once it exists.
    await File('${dir.path}/$stem.json').writeAsString(jsonEncode({
      'device_mac': deviceId,
      'session': r.session,
      'run': r.run,
      'page_seqs': r.pageSeqs,
      'first_absolute_timestamp_ms': r.firstAbsoluteTimestampMs,
    }), flush: true);
  }

  List<File> pendingJson() {
    if (!dir.existsSync()) return [];
    return dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
  }

  int get count => pendingJson().length;
}

class UploadSummary {
  int uploaded = 0;
  int alreadyOnServer = 0;
  int skippedOld = 0;
  int failed = 0;
  String? error;

  @override
  String toString() {
    final parts = <String>[
      if (uploaded > 0) '$uploaded uploaded',
      if (alreadyOnServer > 0) '$alreadyOnServer already in the cloud',
      if (skippedOld > 0) '$skippedOld older than the limit (kept on the Pendant)',
      if (failed > 0) '$failed failed',
    ];
    return parts.isEmpty ? 'nothing to upload' : parts.join(', ');
  }
}

class Uploader {
  Uploader({required this.settings, required this.store, required this.log, HttpClient? client})
      : _client = client ?? (HttpClient()..connectionTimeout = const Duration(seconds: 15));

  final AppSettings settings;
  final PendingStore store;
  final void Function(String) log;
  final HttpClient _client;

  /// Uploads every waiting recording. Never throws: problems are logged and
  /// the recording stays on disk for the next try.
  Future<UploadSummary> run({void Function(int done, int total)? progress}) async {
    final summary = UploadSummary();
    if (!settings.configured) {
      summary.error = 'Set the server address and key in Settings first.';
      return summary;
    }
    final files = store.pendingJson();
    var done = 0;
    final cutoff = settings.maxAgeDays > 0
        ? DateTime.now().subtract(Duration(days: settings.maxAgeDays)).millisecondsSinceEpoch
        : 0;
    for (final jsonFile in files) {
      progress?.call(done, files.length);
      final opusFile = File(jsonFile.path.replaceFirst(RegExp(r'\.json$'), '.opus'));
      try {
        final meta = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
        final start = (meta['first_absolute_timestamp_ms'] as num).toInt();
        if (cutoff > 0 && start < cutoff) {
          summary.skippedOld++;
          await _discard(jsonFile, opusFile);
          continue;
        }
        final pages = [
          for (final s in (meta['page_seqs'] as List))
            {'session': meta['session'], 'run': meta['run'], 'seq': s}
        ];
        final check = await _postJson('/v1/ingest/check', {'device_mac': meta['device_mac'], 'pages': pages});
        if ((check['unknown'] as List? ?? const []).isEmpty) {
          summary.alreadyOnServer++;
        } else {
          await _postRecording(meta, await opusFile.readAsBytes());
          summary.uploaded++;
        }
        await _discard(jsonFile, opusFile);
        done++;
      } on _Fatal catch (e) {
        summary.error = e.message;
        log('[upload] ${e.message}');
        break;
      } catch (e) {
        summary.failed++;
        log('[upload failed] ${jsonFile.path.split('/').last}: $e');
      }
    }
    progress?.call(done, files.length);
    return summary;
  }

  Future<void> _discard(File json, File opus) async {
    if (await opus.exists()) await opus.delete();
    await json.delete();
  }

  Future<Map<String, dynamic>> _postJson(String path, Object body) =>
      _send(path, 'application/json', utf8.encode(jsonEncode(body)));

  Future<void> _postRecording(Map<String, dynamic> meta, List<int> opus) async {
    final boundary = '----rememo${Random().nextInt(1 << 32)}';
    final b = BytesBuilder();
    void add(String s) => b.add(utf8.encode(s));
    add('--$boundary\r\nContent-Disposition: form-data; name="metadata"\r\n\r\n');
    add(jsonEncode({
      'device_mac': meta['device_mac'],
      'session': meta['session'],
      'run': meta['run'],
      'page_seqs': meta['page_seqs'],
      'first_absolute_timestamp_ms': meta['first_absolute_timestamp_ms'],
      'chunk_offsets': <Object>[],
    }));
    add('\r\n--$boundary\r\nContent-Disposition: form-data; name="audio"; filename="recording.opus"\r\n'
        'Content-Type: application/octet-stream\r\n\r\n');
    b.add(opus);
    add('\r\n--$boundary--\r\n');
    await _send('/v1/ingest/recordings', 'multipart/form-data; boundary=$boundary', b.takeBytes());
  }

  Future<Map<String, dynamic>> _send(String path, String contentType, List<int> body) async {
    Object? last;
    for (var attempt = 0; attempt < 4; attempt++) {
      try {
        final req = await _client.postUrl(Uri.parse('${settings.serverUrl}$path'));
        req.headers
          ..set('X-API-Key', settings.apiKey)
          ..set('Accept', 'application/json')
          ..set('Content-Type', contentType);
        req.add(body);
        final resp = await req.close().timeout(const Duration(minutes: 2));
        final text = await resp.transform(utf8.decoder).join();
        if (resp.statusCode == 401 || resp.statusCode == 403) {
          throw _Fatal('The server rejected the key. Check the API key in Settings.');
        }
        if (resp.statusCode == 429 || resp.statusCode >= 500) {
          last = 'server returned ${resp.statusCode}';
        } else if (resp.statusCode >= 400) {
          throw StateError('server returned ${resp.statusCode}: ${text.length > 200 ? text.substring(0, 200) : text}');
        } else {
          return text.isEmpty ? <String, dynamic>{} : jsonDecode(text) as Map<String, dynamic>;
        }
      } on _Fatal {
        rethrow;
      } on SocketException catch (e) {
        last = e.message;
        if (attempt == 0) {
          // No point retrying a server we cannot reach at all.
          throw _Fatal('Cannot reach the server at ${settings.serverUrl}. Are you on the same Wi-Fi as the computer running it?');
        }
      } on TimeoutException {
        last = 'timed out';
      }
      await Future<void>.delayed(Duration(seconds: 1 << attempt));
    }
    throw StateError('gave up after 4 tries ($last)');
  }
}

class _Fatal implements Exception {
  _Fatal(this.message);
  final String message;
}
