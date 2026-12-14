import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spike/api/cloud_api.dart';

void main() {
  late HttpServer server;
  late String url;
  late List<String> seen;
  late int loginStatus;

  setUp(() async {
    seen = [];
    loginStatus = 200;
    server = await HttpServer.bind('127.0.0.1', 0);
    url = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      final body = await utf8.decoder.bind(req).join();
      seen.add('${req.method} ${req.uri.path} key=${req.headers.value('x-api-key')} '
          'auth=${req.headers.value('authorization')}');
      final r = req.response..headers.contentType = ContentType.json;
      switch (req.uri.path) {
        case '/v1/auth/login':
        case '/v1/auth/register':
          r.statusCode = loginStatus;
          r.write(jsonEncode({'access_token': 'tok', 'refresh_token': 'ref'}));
        case '/v1/api-keys':
          r.statusCode = 201;
          r.write(jsonEncode({'key': 'rm_phonekey'}));
        case '/v1/lifelogs':
          r.write(jsonEncode({
            'data': {
              'lifelogs': [
                {
                  'id': 'b',
                  'title': 'Later',
                  'status': 'processing',
                  'startTime': '2026-12-14T20:00:00+00:00',
                  'durationMs': 7000,
                },
                {
                  'id': 'a',
                  'title': 'Hello',
                  'status': 'ready',
                  'startTime': '2026-12-14T09:00:00+00:00',
                  'durationMs': 5000,
                  'contents': [
                    {'type': 'heading1', 'content': 'Hello'},
                    {'type': 'blockquote', 'content': ' Hi there ', 'startOffsetMs': 1200},
                  ],
                },
              ]
            },
            'meta': {'lifelogs': {'count': 2}},
          }));
          seen.add('query ${req.uri.query}');
        case '/v1/lifelogs/a/audio.wav':
          r.statusCode = 200;
          r.headers.contentType = ContentType('audio', 'wav');
          r.add([82, 73, 70, 70]);
        default:
          r.statusCode = body.isEmpty ? 404 : 400;
      }
      await r.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('sign in creates a key for the phone and never sends the password to the key call', () async {
    final key = await CloudApi.signIn(serverUrl: url, email: ' a@b.com ', password: 'secret-pass');
    expect(key, 'rm_phonekey');
    expect(seen, [
      'POST /v1/auth/login key=null auth=null',
      'POST /v1/api-keys key=null auth=Bearer tok',
    ]);
  });

  test('a wrong password gives a plain message', () async {
    loginStatus = 401;
    expect(
      () => CloudApi.signIn(serverUrl: url, email: 'a@b.com', password: 'x'),
      throwsA(isA<CloudException>().having((e) => e.message, 'message', 'The email or password is not right.')),
    );
  });

  test('creating an account uses register', () async {
    await CloudApi.signIn(serverUrl: url, email: 'a@b.com', password: 'secret-pass', createAccount: true);
    expect(seen.first, startsWith('POST /v1/auth/register'));
  });

  test('a day comes back oldest first with transcript lines and local times', () async {
    final api = CloudApi(serverUrl: url, apiKey: 'rm_k');
    final day = await api.day(DateTime(2026, 12, 14));
    expect(day.map((c) => c.id), ['a', 'b']);
    expect(day.first.isReady, isTrue);
    expect(day.first.lines.single.text, 'Hi there');
    expect(day.first.lines.single.offsetMs, 1200);
    expect(day.first.preview, 'Hi there');
    expect(day.last.preview, 'Being written up...');
    expect(day.first.start.isUtc, isFalse);
    expect(seen.first, 'GET /v1/lifelogs key=rm_k auth=null');
    expect(seen.last, contains('start=2026-12-14T00%3A00%3A00'));
    expect(seen.last, contains('includeContents=true'));
  });

  test('audio is downloaded as a file', () async {
    final tmp = await Directory.systemTemp.createTemp('aud');
    final api = CloudApi(serverUrl: url, apiKey: 'rm_k');
    final f = await api.downloadAudio('a', File('${tmp.path}/a.wav'));
    expect(await f.readAsBytes(), [82, 73, 70, 70]);
    await expectLater(
      api.downloadAudio('zzz', File('${tmp.path}/z.wav')),
      throwsA(isA<CloudException>()),
    );
  });

  test('an unreachable server says so in plain words', () async {
    final dead = await HttpServer.bind('127.0.0.1', 0);
    final port = dead.port;
    await dead.close(force: true);
    await expectLater(
      CloudApi.signIn(serverUrl: 'http://127.0.0.1:$port', email: 'a@b.com', password: 'x'),
      throwsA(isA<CloudException>().having((e) => e.message, 'm', contains('Cannot reach the server'))),
    );
  });
}
