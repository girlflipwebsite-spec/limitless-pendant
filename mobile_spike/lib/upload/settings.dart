import 'dart:convert';
import 'dart:io';

/// Where to upload and how far back. Saved as settings.json in the app folder.
class AppSettings {
  AppSettings({
    this.serverUrl = '',
    this.apiKey = '',
    this.maxAgeDays = 7,
    this.autoSync = true,
    this.syncEveryMin = 15,
    this.email = '',
  });

  String serverUrl; // e.g. http://192.168.1.20:8000  (no trailing slash)
  String apiKey; // rm_...
  int maxAgeDays; // 0 = upload everything
  bool autoSync;
  int syncEveryMin; // how often auto sync runs while the app is open
  String email; // only to show which account this phone uses

  bool get configured => serverUrl.isNotEmpty && apiKey.isNotEmpty;

  static Future<AppSettings> load(File file) async {
    try {
      final j = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return AppSettings(
        serverUrl: (j['server_url'] as String? ?? '').trim(),
        apiKey: (j['api_key'] as String? ?? '').trim(),
        maxAgeDays: (j['max_age_days'] as num?)?.toInt() ?? 7,
        autoSync: j['auto_sync'] as bool? ?? true,
        syncEveryMin: ((j['sync_every_min'] as num?)?.toInt() ?? 15).clamp(5, 120),
        email: (j['email'] as String? ?? '').trim(),
      );
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> save(File file) async {
    serverUrl = normalizeUrl(serverUrl);
    apiKey = apiKey.trim();
    await file.writeAsString(jsonEncode({
      'server_url': serverUrl,
      'api_key': apiKey,
      'max_age_days': maxAgeDays,
      'auto_sync': autoSync,
      'sync_every_min': syncEveryMin,
      'email': email,
    }));
  }
}

String normalizeUrl(String raw) {
  var u = raw.trim();
  if (u.isEmpty) return u;
  if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'http://$u';
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}
