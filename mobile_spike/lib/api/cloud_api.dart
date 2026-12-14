import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// One spoken line of a conversation.
class TranscriptLine {
  TranscriptLine({required this.text, required this.offsetMs});
  final String text;
  final int offsetMs;
}

/// One conversation as the cloud describes it. Times are already in the
/// phone's own time zone.
class Conversation {
  Conversation({
    required this.id,
    required this.title,
    required this.status,
    required this.start,
    required this.durationMs,
    this.lines = const [],
    this.error,
  });

  final String id;
  final String title;
  final String status; // queued | processing | ready | failed
  final DateTime start;
  final int durationMs;
  final List<TranscriptLine> lines;
  final String? error;

  bool get isReady => status == 'ready';
  bool get isFailed => status == 'failed';

  String get preview {
    if (lines.isNotEmpty) return lines.first.text;
    if (isFailed) return 'Could not be read';
    return isReady ? title : 'Being written up...';
  }

  factory Conversation.fromJson(Map<String, dynamic> j) {
    final lines = <TranscriptLine>[];
    for (final c in (j['contents'] as List? ?? const [])) {
      final m = c as Map<String, dynamic>;
      if (m['type'] == 'blockquote') {
        lines.add(TranscriptLine(
          text: (m['content'] as String? ?? '').trim(),
          offsetMs: (m['startOffsetMs'] as num?)?.toInt() ?? 0,
        ));
      }
    }
    return Conversation(
      id: j['id'] as String,
      title: j['title'] as String? ?? '',
      status: j['status'] as String? ?? 'processing',
      start: DateTime.parse(j['startTime'] as String).toLocal(),
      durationMs: (j['durationMs'] as num?)?.toInt() ?? 0,
      lines: lines,
      error: j['error'] as String?,
    );
  }
}

/// A problem the user can read: no stack traces, no codes.
class CloudException implements Exception {
  CloudException(this.message, {this.unauthorized = false});
  final String message;
  final bool unauthorized;
  @override
  String toString() => message;
}

String _isoWithOffset(DateTime t) {
  final off = t.timeZoneOffset;
  final sign = off.isNegative ? '-' : '+';
  final a = off.abs();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}T'
      '${two(t.hour)}:${two(t.minute)}:${two(t.second)}$sign${two(a.inHours)}:${two(a.inMinutes % 60)}';
}

/// Talks to the Rememo cloud with the phone's API key.
class CloudApi {
  CloudApi({required this.serverUrl, required this.apiKey, HttpClient? client})
      : _client = client ?? (HttpClient()..connectionTimeout = const Duration(seconds: 10));

  final String serverUrl;
  final String apiKey;
  final HttpClient _client;

  /// Signs in (or creates the account) with email and password, then asks the
  /// server for a key for this phone. The password is used once and never kept.
  static Future<String> signIn({
    required String serverUrl,
    required String email,
    required String password,
    bool createAccount = false,
    HttpClient? client,
  }) async {
    final http = client ?? (HttpClient()..connectionTimeout = const Duration(seconds: 10));
    try {
      final tokens = await _json(
        http,
        'POST',
        Uri.parse('$serverUrl/v1/auth/${createAccount ? 'register' : 'login'}'),
        body: {'email': email.trim(), 'password': password},
        wrongLoginMessage: createAccount
            ? 'Could not create the account. Try another email or a longer password.'
            : 'The email or password is not right.',
      );
      final created = await _json(
        http,
        'POST',
        Uri.parse('$serverUrl/v1/api-keys'),
        body: {'name': 'Phone'},
        headers: {'Authorization': 'Bearer ${tokens['access_token']}'},
      );
      final key = created['key'] as String?;
      if (key == null || key.isEmpty) throw CloudException('The server did not give this phone a key.');
      return key;
    } finally {
      if (client == null) http.close();
    }
  }

  Map<String, String> get _headers => {'X-API-Key': apiKey};

  /// Everything recorded on one local calendar day, oldest first.
  Future<List<Conversation>> day(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final uri = Uri.parse('$serverUrl/v1/lifelogs').replace(queryParameters: {
      'start': _isoWithOffset(start),
      'end': _isoWithOffset(end),
      'timezone': 'UTC',
      'limit': '100',
      'includeMarkdown': 'false',
      'includeContents': 'true',
    });
    final j = await _json(_client, 'GET', uri, headers: _headers);
    final list = ((j['data'] as Map<String, dynamic>)['lifelogs'] as List)
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  Future<Conversation> conversation(String id) async {
    final uri = Uri.parse('$serverUrl/v1/lifelogs/$id').replace(queryParameters: {'timezone': 'UTC'});
    final j = await _json(_client, 'GET', uri, headers: _headers);
    return Conversation.fromJson((j['data'] as Map<String, dynamic>)['lifelog'] as Map<String, dynamic>);
  }

  /// Downloads the recording as WAV into [dest] (phones cannot all play Ogg Opus).
  Future<File> downloadAudio(String id, File dest) async {
    try {
      final req = await _client.getUrl(Uri.parse('$serverUrl/v1/lifelogs/$id/audio.wav'));
      _headers.forEach(req.headers.set);
      final resp = await req.close().timeout(const Duration(minutes: 2));
      if (resp.statusCode == 404) {
        await resp.drain<void>();
        throw CloudException('The audio is not ready yet. Try again in a minute.');
      }
      if (resp.statusCode >= 400) {
        await resp.drain<void>();
        throw CloudException('The server could not send the audio (${resp.statusCode}).');
      }
      final sink = dest.openWrite();
      await resp.pipe(sink);
      return dest;
    } on SocketException {
      throw CloudException(_unreachable(serverUrl));
    } on TimeoutException {
      throw CloudException('The server took too long to answer.');
    }
  }

  static String _unreachable(String url) =>
      'Cannot reach the server at $url. Is the phone on the same Wi-Fi as the computer, and is the computer on?';

  static Future<Map<String, dynamic>> _json(
    HttpClient http,
    String method,
    Uri uri, {
    Object? body,
    Map<String, String> headers = const {},
    String? wrongLoginMessage,
  }) async {
    try {
      final req = await http.openUrl(method, uri);
      headers.forEach(req.headers.set);
      req.headers.set('Accept', 'application/json');
      if (body != null) {
        req.headers.set('Content-Type', 'application/json');
        req.add(utf8.encode(jsonEncode(body)));
      }
      final resp = await req.close().timeout(const Duration(seconds: 30));
      final text = await resp.transform(utf8.decoder).join();
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        throw CloudException(wrongLoginMessage ?? 'Please sign in again.', unauthorized: true);
      }
      if (resp.statusCode >= 400) {
        throw CloudException(wrongLoginMessage ?? 'The server said no (${resp.statusCode}).');
      }
      return text.isEmpty ? <String, dynamic>{} : jsonDecode(text) as Map<String, dynamic>;
    } on SocketException {
      throw CloudException(_unreachable('${uri.scheme}://${uri.authority}'));
    } on TimeoutException {
      throw CloudException('The server took too long to answer.');
    } on FormatException {
      throw CloudException('The server sent something unexpected. Is the address right?');
    }
  }

  void close() => _client.close();
}
