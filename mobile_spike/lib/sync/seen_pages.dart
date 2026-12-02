import 'dart:convert';
import 'dart:io';

import 'recordings.dart';

/// Local set of page keys (session, run, seq) already downloaded, so a second
/// sync can report "new" vs "already seen". Optionally persisted to a file.
/// Marking a page seen never touches the Pendant.
class SeenPages {
  SeenPages({this.file, Set<String>? initial}) : _keys = initial ?? <String>{};

  final File? file;
  final Set<String> _keys;

  int get length => _keys.length;
  bool isNew(PageKey key) => !_keys.contains(key.id);
  void markSeen(PageKey key) => _keys.add(key.id);

  static Future<SeenPages> load(File file) async {
    try {
      if (await file.exists()) {
        final list = jsonDecode(await file.readAsString()) as List;
        return SeenPages(file: file, initial: list.cast<String>().toSet());
      }
    } catch (_) {
      // Corrupt file: start empty. Worst case we re-download pages, which is
      // harmless (the device is never modified).
    }
    return SeenPages(file: file);
  }

  Future<void> save() async {
    final f = file;
    if (f == null) return;
    await f.writeAsString(jsonEncode(_keys.toList()), flush: true);
  }
}
