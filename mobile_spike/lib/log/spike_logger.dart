import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Timestamped log shown on screen and appended to a file in the app
/// documents folder. Timestamps are ISO-8601 in UTC (suffix Z).
///
/// Only counts, states and errors are logged: never audio or conversation
/// content (mobile/CLAUDE.md).
class SpikeLogger extends ChangeNotifier {
  SpikeLogger({this.file, this.header = '', DateTime Function()? clock, this.maxLines = 2000})
      : _clock = clock ?? DateTime.now;

  final File? file;

  /// "Rememo BLE spike v0.1.0 (build 1)": first line on screen and in every
  /// shared file.
  final String header;
  final int maxLines;
  final DateTime Function() _clock;

  final List<String> lines = [];
  Future<void> _writes = Future.value();

  String _stamp() => _clock().toUtc().toIso8601String();

  void log(String message) {
    final line = '${_stamp()} $message';
    lines.add(line);
    if (lines.length > maxLines) lines.removeRange(0, lines.length - maxLines);
    debugPrint(line);
    _append(line);
    notifyListeners();
  }

  void _append(String line) {
    final f = file;
    if (f == null) return;
    _writes = _writes
        .then((_) => f.writeAsString('$line\n', mode: FileMode.append, flush: true))
        .catchError((Object _) => f);
  }

  /// Marks the start of an app run in the persistent file.
  void logAppStart() => log('=== app start: $header ===');

  /// Writes header + whole log to a new file in [dir] and returns it. This is
  /// the single file Share Log shares.
  Future<File> exportForSharing(Directory dir) async {
    await _writes; // make sure everything is on disk
    final body = (file != null && await file!.exists())
        ? await file!.readAsString()
        : '${lines.join('\n')}\n';
    final stamp = _stamp().replaceAll(':', '').replaceAll('-', '').split('.').first;
    final out = File('${dir.path}/rememo_spike_log_$stamp.txt');
    await out.writeAsString('$header\n'
        'Log exported ${_stamp()} (all timestamps UTC)\n'
        '${'-' * 60}\n'
        '$body');
    return out;
  }
}
