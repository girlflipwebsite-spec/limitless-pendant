import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spike/api/cloud_api.dart';
import 'package:spike/audio/audio_port.dart';
import 'package:spike/ui/common.dart';
import 'package:spike/ui/conversation_screen.dart';
import 'package:spike/ui/day_conversations.dart';
import 'package:spike/ui/sign_in_screen.dart';

Conversation conv(String id, {String status = 'ready', List<TranscriptLine> lines = const []}) => Conversation(
      id: id,
      title: 'Title $id',
      status: status,
      start: DateTime(2026, 12, 14, 14, 15),
      durationMs: 5000,
      lines: lines,
    );

class FakePlayer implements AudioPort {
  final _pos = StreamController<Duration>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  final calls = <String>[];
  @override
  Stream<Duration> get position => _pos.stream;
  @override
  Stream<bool> get playing => _playing.stream;
  @override
  Duration? get duration => const Duration(seconds: 5);
  @override
  Future<void> load(String filePath) async => calls.add('load');
  @override
  Future<void> play() async {
    calls.add('play');
    _playing.add(true);
  }

  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> seek(Duration to) async => calls.add('seek ${to.inMilliseconds}');
  @override
  Future<void> dispose() async {}
}

Widget wrap(Widget w) => MaterialApp(home: Scaffold(body: SingleChildScrollView(child: w)));

void main() {
  test('friendly labels', () {
    expect(timeLabel(DateTime(2026, 1, 1, 14, 5)), '2:05 PM');
    expect(timeLabel(DateTime(2026, 1, 1, 0, 0)), '12:00 AM');
    expect(durationLabel(5000), '5 sec');
    expect(durationLabel(130000), '2 min');
    expect(durationLabel(3900000), '1 h 5 min');
    expect(dayLabel(DateTime(2026, 12, 14)), 'Monday, 14 Dec');
    expect(agoLabel(DateTime(2026, 1, 1, 12, 0), now: DateTime(2026, 1, 1, 12, 4)), '4 min ago');
  });

  testWidgets('a day shows its conversations in plain words', (t) async {
    await t.pumpWidget(wrap(DayConversations(
      day: DateTime.now(),
      autoRefresh: false,
      loadDay: (_) async => [
        conv('a', lines: [TranscriptLine(text: 'Hello there', offsetMs: 0)]),
        conv('b', status: 'processing'),
        conv('c', status: 'failed'),
      ],
      onOpen: (_) {},
    )));
    await t.pumpAndSettle();
    expect(find.text('Hello there'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Writing it up...'), findsOneWidget);
    expect(find.text('Could not be read'), findsNWidgets(2)); // chip + preview
    expect(find.textContaining('2:15 PM · 5 sec'), findsNWidgets(3));
  });

  testWidgets('an empty today explains what happens next', (t) async {
    await t.pumpWidget(wrap(DayConversations(
      day: DateTime.now(),
      autoRefresh: false,
      loadDay: (_) async => [],
      onOpen: (_) {},
    )));
    await t.pumpAndSettle();
    expect(find.textContaining('Nothing recorded yet today'), findsOneWidget);
  });

  testWidgets('an error shows a readable message and Try again works', (t) async {
    var calls = 0;
    await t.pumpWidget(wrap(DayConversations(
      day: DateTime.now(),
      autoRefresh: false,
      loadDay: (_) async {
        calls++;
        if (calls == 1) throw CloudException('Cannot reach the server at http://x.');
        return [conv('a', lines: [TranscriptLine(text: 'Back again', offsetMs: 0)])];
      },
      onOpen: (_) {},
    )));
    await t.pumpAndSettle();
    expect(find.textContaining('Cannot reach the server'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Back again'), findsOneWidget);
  });

  testWidgets('tapping a card opens it', (t) async {
    Conversation? opened;
    await t.pumpWidget(wrap(DayConversations(
      day: DateTime.now(),
      autoRefresh: false,
      loadDay: (_) async => [conv('a', lines: [TranscriptLine(text: 'Open me', offsetMs: 0)])],
      onOpen: (c) => opened = c,
    )));
    await t.pumpAndSettle();
    await t.tap(find.text('Open me'));
    expect(opened?.id, 'a');
  });

  testWidgets('the transcript line seeks the audio and plays', (t) async {
    final player = FakePlayer();
    final file = File('/not/read/by/the/fake/a.wav'); // real file IO would hang inside testWidgets
    await t.pumpWidget(MaterialApp(
      home: ConversationScreen(
        conversation: conv('a', lines: [
          TranscriptLine(text: 'First line', offsetMs: 0),
          TranscriptLine(text: 'Second line', offsetMs: 3000),
        ]),
        fetchAudio: (_) async => file,
        makePlayer: () => player,
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('First line'), findsOneWidget);
    await t.tap(find.text('Second line'));
    await t.pumpAndSettle();
    expect(player.calls, ['load', 'seek 3000', 'play']);
  });

  testWidgets('audio that is not ready shows a plain message, not a crash', (t) async {
    await t.pumpWidget(MaterialApp(
      home: ConversationScreen(
        conversation: conv('a'),
        fetchAudio: (_) async => throw CloudException('The audio is not ready yet. Try again in a minute.'),
        makePlayer: FakePlayer.new,
      ),
    ));
    await t.tap(find.byTooltip('Play'));
    await t.pumpAndSettle();
    expect(find.textContaining('not ready yet'), findsOneWidget);
  });

  testWidgets('sign in asks for all three boxes, then reports a wrong password in plain words', (t) async {
    var attempts = 0;
    await t.pumpWidget(MaterialApp(
      home: SignInScreen(onSignIn: ({required serverUrl, required email, required password, required createAccount}) async {
        attempts++;
        throw CloudException('The email or password is not right.');
      }),
    ));
    await t.tap(find.text('Sign in'));
    await t.pump();
    expect(find.text('Please fill in all three boxes.'), findsOneWidget);
    expect(attempts, 0);

    await t.enterText(find.widgetWithText(TextField, 'Server address'), '192.168.1.20:8000');
    await t.enterText(find.widgetWithText(TextField, 'Email'), 'erica@example.com');
    await t.enterText(find.widgetWithText(TextField, 'Password'), 'nope');
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();
    expect(attempts, 1);
    expect(find.text('The email or password is not right.'), findsOneWidget);
  });
}
