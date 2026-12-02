import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spike/ble/pendant_transport.dart';
import 'package:spike/ble/replay_transport.dart';
import 'package:spike/gen/pendant.pb.dart';
import 'package:spike/sync/expected.dart';
import 'package:spike/sync/seen_pages.dart';
import 'package:spike/sync/sync_engine.dart';

/// Every fixture folder under assets/fixtures that has both a
/// notifications.jsonl and an expected.json. Drop a real capture from
/// prompt 02a in there and it is picked up automatically.
List<Directory> fixtureDirs() {
  final root = Directory('assets/fixtures');
  if (!root.existsSync()) return [];
  return root
      .listSync()
      .whereType<Directory>()
      .where((d) =>
          File('${d.path}/notifications.jsonl').existsSync() &&
          File('${d.path}/expected.json').existsSync())
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

SyncEngine engineFor(ReplayTransport t, SeenPages seen, List<String> log) => SyncEngine(
      transport: t,
      log: log.add,
      seen: seen,
      commandTimeout: const Duration(seconds: 2),
      idleTimeout: const Duration(milliseconds: 300),
      firstPageTimeout: const Duration(seconds: 3),
      pollInterval: const Duration(milliseconds: 20),
    );

void main() {
  final dirs = fixtureDirs();

  test('at least one fixture is bundled', () {
    expect(dirs, isNotEmpty);
  });

  for (final dir in dirs) {
    group('fixture ${dir.path.split('/').last}', () {
      late List<ReplayEvent> events;
      late Object? expected;

      setUp(() {
        events = parseNotificationsJsonl(File('${dir.path}/notifications.jsonl').readAsStringSync());
        expected = jsonDecode(File('${dir.path}/expected.json').readAsStringSync());
      });

      test('replay produces exactly the recordings in expected.json', () async {
        final t = ReplayTransport(events); // speed 0: no delays
        await t.connect();
        final log = <String>[];
        final report = await engineFor(t, SeenPages(), log).sync();

        expect(compareWithExpected(report, expected), isEmpty, reason: log.join('\n'));
        expect(report.anyEncrypted, isFalse);
        expect(report.interrupted, isFalse);
        expect(log.any((l) => l.contains('Sync finished')), isTrue);
      });

      test('a second sync on the same seen-set reports everything as already seen', () async {
        final seen = SeenPages();
        final first = ReplayTransport(events);
        await first.connect();
        final r1 = await engineFor(first, seen, []).sync();

        final second = ReplayTransport(events);
        await second.connect();
        final r2 = await engineFor(second, seen, []).sync();

        expect(r2.pagesReceived, r1.pagesReceived);
        expect(r2.pagesNew, 0);
        expect(r2.pagesAlreadySeen, r1.pagesReceived);
        expect(r2.recordings, isEmpty);
      });

      test('only allowlisted commands are ever written, download is batch mode', () async {
        final t = ReplayTransport(events);
        await t.connect();
        await engineFor(t, SeenPages(), []).sync();

        const allowed = {
          ServerCommandMsg_Content.setCurrentTime,
          ServerCommandMsg_Content.getDeviceStatus,
          ServerCommandMsg_Content.getDeviceInfo,
          ServerCommandMsg_Content.downloadFlashPages,
        };
        expect(t.written, hasLength(4));
        for (final raw in t.written) {
          final env = BLEMessageFromNativeToPendant.fromBuffer(raw);
          final cmd = ServerCommandMsg.fromBuffer(env.payload);
          expect(allowed, contains(cmd.whichContent()));
          if (cmd.whichContent() == ServerCommandMsg_Content.downloadFlashPages) {
            expect(cmd.downloadFlashPages.batchModeEnabled, isTrue);
            expect(cmd.downloadFlashPages.realTimeModeEnabled, isFalse);
          }
        }
      });
    });
  }

  test('timed replay (speed 50x) gives the same result as instant replay', () async {
    final dir = dirs.first;
    final events = parseNotificationsJsonl(File('${dir.path}/notifications.jsonl').readAsStringSync());
    final expected = jsonDecode(File('${dir.path}/expected.json').readAsStringSync());
    final t = ReplayTransport(events, speed: 50);
    await t.connect();
    final report = await engineFor(t, SeenPages(), []).sync();
    expect(compareWithExpected(report, expected), isEmpty);
  });

  test('a mismatch is actually detected (the comparison is not vacuous)', () async {
    final dir = dirs.first;
    final events = parseNotificationsJsonl(File('${dir.path}/notifications.jsonl').readAsStringSync());
    final expected = jsonDecode(File('${dir.path}/expected.json').readAsStringSync()) as Map;
    final t = ReplayTransport(events);
    await t.connect();
    final report = await engineFor(t, SeenPages(), []).sync();

    final tampered = jsonDecode(jsonEncode(expected)) as Map;
    (tampered['recordings'] as List)[0]['sha256'] = '00' * 32;
    expect(compareWithExpected(report, tampered), isNotEmpty);
  });

  test('a link drop mid-download is reported and keeps the pages received', () async {
    final dir = dirs.first;
    final events = parseNotificationsJsonl(File('${dir.path}/notifications.jsonl').readAsStringSync());
    final t = ReplayTransport(events, speed: 1); // real time so we can cut it
    await t.connect();
    final log = <String>[];
    final future = engineFor(t, SeenPages(), log).sync();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await t.disconnect();
    final report = await future;
    expect(report.interrupted, isTrue);
    expect(t.state, TransportState.disconnected);
    expect(log.any((l) => l.contains('connection dropped')), isTrue);
  });

  test('syncing while not connected is refused', () async {
    final t = ReplayTransport(const []);
    expect(() => engineFor(t, SeenPages(), []).sync(), throwsStateError);
  });
}
