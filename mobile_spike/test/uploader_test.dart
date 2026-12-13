import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spike/sync/recordings.dart';
import 'package:spike/upload/settings.dart';
import 'package:spike/upload/uploader.dart';

RecordingSummary rec({int ts = 0, List<int> seqs = const [0, 1]}) => RecordingSummary(
      session: 5,
      run: 1,
      firstAbsoluteTimestampMs: ts == 0 ? DateTime.now().millisecondsSinceEpoch : ts,
      pageCount: seqs.length,
      opusBytes: 4,
      encryptedBytes: 0,
      sha256: 'x',
      opusData: Uint8List.fromList([1, 2, 3, 4]),
      pageSeqs: seqs,
    );

void main() {
  late Directory tmp;
  late HttpServer server;
  late List<String> paths;
  late bool serverHasPages;
  late int status;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('upl');
    paths = [];
    serverHasPages = false;
    status = 200;
    server = await HttpServer.bind('127.0.0.1', 0);
    server.listen((req) async {
      paths.add('${req.method} ${req.uri.path} key=${req.headers.value('x-api-key')}');
      await req.drain<void>();
      req.response.statusCode = status;
      req.response.headers.contentType = ContentType.json;
      if (req.uri.path.endsWith('/check')) {
        req.response.write(jsonEncode({'unknown': serverHasPages ? [] : [{'session': 5, 'run': 1, 'seq': 0}]}));
      } else {
        req.response.write(jsonEncode({'recording_id': 'r1', 'status': 'queued', 'duplicate': false}));
      }
      await req.response.close();
    });
  });
  tearDown(() async {
    await server.close(force: true);
    await tmp.delete(recursive: true);
  });

  AppSettings cfg({int days = 7}) =>
      AppSettings(serverUrl: 'http://127.0.0.1:${server.port}', apiKey: 'rm_test', maxAgeDays: days);

  test('uploads a pending recording and removes it from disk', () async {
    final store = PendingStore(Directory('${tmp.path}/p'));
    await store.save(rec(), 'phone-x');
    expect(store.count, 1);
    final s = await Uploader(settings: cfg(), store: store, log: (_) {}).run();
    expect(s.uploaded, 1);
    expect(store.count, 0);
    expect(paths.first, contains('/v1/ingest/check key=rm_test'));
    expect(paths.last, contains('POST /v1/ingest/recordings'));
  });

  test('skips upload when the server already has every page', () async {
    serverHasPages = true;
    final store = PendingStore(Directory('${tmp.path}/p'));
    await store.save(rec(), 'phone-x');
    final s = await Uploader(settings: cfg(), store: store, log: (_) {}).run();
    expect(s.alreadyOnServer, 1);
    expect(paths.length, 1);
    expect(store.count, 0);
  });

  test('a rejected key keeps the recording on disk', () async {
    status = 401;
    final store = PendingStore(Directory('${tmp.path}/p'));
    await store.save(rec(), 'phone-x');
    final s = await Uploader(settings: cfg(), store: store, log: (_) {}).run();
    expect(s.error, contains('key'));
    expect(store.count, 1);
  });

  test('recordings older than the limit are dropped from the queue, not uploaded', () async {
    final store = PendingStore(Directory('${tmp.path}/p'));
    final old = DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch;
    await store.save(rec(ts: old), 'phone-x');
    final s = await Uploader(settings: cfg(), store: store, log: (_) {}).run();
    expect(s.skippedOld, 1);
    expect(paths, isEmpty);
  });

  test('unreachable server keeps the recording', () async {
    final store = PendingStore(Directory('${tmp.path}/p'));
    await store.save(rec(), 'phone-x');
    final bad = AppSettings(serverUrl: 'http://127.0.0.1:1', apiKey: 'rm_test');
    final s = await Uploader(settings: bad, store: store, log: (_) {}).run();
    expect(s.error, contains('Cannot reach'));
    expect(store.count, 1);
  });

  test('recordings without a valid timestamp are never queued', () async {
    final store = PendingStore(Directory('${tmp.path}/p'));
    await store.save(RecordingSummary(
        session: 1, run: 1, firstAbsoluteTimestampMs: 0, pageCount: 1, opusBytes: 1,
        encryptedBytes: 0, sha256: 'x', opusData: Uint8List(1), pageSeqs: [0]), 'd');
    expect(store.count, 0);
  });
}
