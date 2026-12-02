import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spike/log/spike_logger.dart';

void main() {
  test('lines carry an ISO timestamp and the shared file starts with the version header', () async {
    final dir = Directory.systemTemp.createTempSync('spike_log_test');
    addTearDown(() => dir.deleteSync(recursive: true));

    final logger = SpikeLogger(
      file: File('${dir.path}/spike_log.txt'),
      header: 'Rememo BLE spike v0.1.0 (build 7)',
      clock: () => DateTime.utc(2026, 12, 2, 9, 30, 15),
    );
    logger.logAppStart();
    logger.log('Connect attempt 1');
    logger.log('Connected to Pendant');

    expect(logger.lines[1], '2026-12-02T09:30:15.000Z Connect attempt 1');

    final shared = await logger.exportForSharing(dir);
    final text = await shared.readAsString();
    expect(text.split('\n').first, 'Rememo BLE spike v0.1.0 (build 7)');
    expect(text, contains('2026-12-02T09:30:15.000Z Connect attempt 1'));
    expect(text, contains('2026-12-02T09:30:15.000Z Connected to Pendant'));
    expect(text, contains('=== app start: Rememo BLE spike v0.1.0 (build 7) ==='));
  });
}
