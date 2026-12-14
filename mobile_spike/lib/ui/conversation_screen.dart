import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../api/cloud_api.dart';
import '../audio/audio_port.dart';
import 'common.dart';

/// One conversation: play it, read it, share it.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.conversation,
    required this.fetchAudio,
    AudioPort Function()? makePlayer,
  }) : makePlayer = makePlayer ?? JustAudioPort.new;

  final Conversation conversation;

  /// Downloads (or finds already downloaded) the WAV for this conversation.
  final Future<File> Function(Conversation c) fetchAudio;
  final AudioPort Function() makePlayer;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  AudioPort? _player;
  File? _file;
  bool _loading = false;
  bool _playing = false;
  String? _error;
  Duration _pos = Duration.zero;
  final List<StreamSubscription<Object?>> _subs = [];

  Conversation get c => widget.conversation;

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _ensurePlayer() async {
    if (_player != null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await widget.fetchAudio(c);
      final p = widget.makePlayer();
      await p.load(file.path);
      _subs
        ..add(p.position.listen((d) {
          if (mounted) setState(() => _pos = d);
        }))
        ..add(p.playing.listen((v) {
          if (mounted) setState(() => _playing = v);
        }));
      if (!mounted) {
        await p.dispose();
        return;
      }
      setState(() {
        _file = file;
        _player = p;
        _loading = false;
      });
    } on CloudException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'The audio could not be played.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _toggle() async {
    await _ensurePlayer();
    final p = _player;
    if (p == null) return;
    if (_playing) {
      await p.pause();
    } else {
      await p.play();
    }
  }

  Future<void> _skip(int seconds) async {
    await _ensurePlayer();
    final p = _player;
    if (p == null) return;
    final total = p.duration ?? Duration(milliseconds: c.durationMs);
    var to = _pos + Duration(seconds: seconds);
    if (to < Duration.zero) to = Duration.zero;
    if (to > total) to = total;
    await p.seek(to);
  }

  Future<void> _jump(TranscriptLine line) async {
    await _ensurePlayer();
    final p = _player;
    if (p == null) return;
    await p.seek(Duration(milliseconds: line.offsetMs));
    await p.play();
  }

  int get _currentLine {
    var current = -1;
    for (var i = 0; i < c.lines.length; i++) {
      if (c.lines[i].offsetMs <= _pos.inMilliseconds) current = i;
    }
    return current;
  }

  String get _transcriptText => [
        '${dayLabel(c.start)}, ${timeLabel(c.start)}',
        '',
        for (final l in c.lines) l.text,
      ].join('\n');

  Future<void> _shareAudio() async {
    await _ensurePlayer();
    final f = _file;
    if (f == null) return;
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path)]));
  }

  Future<void> _shareText() =>
      SharePlus.instance.share(ShareParams(text: _transcriptText, subject: 'Rememo transcript'));

  @override
  Widget build(BuildContext context) {
    final total = _player?.duration ?? Duration(milliseconds: c.durationMs);
    final now = _currentLine;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('Conversation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('${timeLabel(c.start)} · ${durationLabel(c.durationMs)}',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            Text(dayLabel(c.start), style: const TextStyle(color: kMuted)),
            const SizedBox(height: 14),
            if (c.isReady || _player != null)
              card(Column(children: [
                Slider(
                  value: _pos.inMilliseconds.clamp(0, total.inMilliseconds == 0 ? 1 : total.inMilliseconds).toDouble(),
                  max: (total.inMilliseconds == 0 ? 1 : total.inMilliseconds).toDouble(),
                  onChanged: _player == null ? null : (v) => _player!.seek(Duration(milliseconds: v.round())),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_mmss(_pos), style: const TextStyle(color: kMuted)),
                  Text(_mmss(total), style: const TextStyle(color: kMuted)),
                ]),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(
                    iconSize: 32,
                    tooltip: 'Back 10 seconds',
                    onPressed: _loading ? null : () => _skip(-10),
                    icon: const Icon(Icons.replay_10),
                  ),
                  const SizedBox(width: 12),
                  _loading
                      ? const SizedBox(width: 56, height: 56, child: Center(child: CircularProgressIndicator()))
                      : IconButton.filled(
                          iconSize: 36,
                          style: IconButton.styleFrom(backgroundColor: kAccent),
                          tooltip: _playing ? 'Pause' : 'Play',
                          onPressed: _toggle,
                          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                        ),
                  const SizedBox(width: 12),
                  IconButton(
                    iconSize: 32,
                    tooltip: 'Forward 10 seconds',
                    onPressed: _loading ? null : () => _skip(10),
                    icon: const Icon(Icons.forward_10),
                  ),
                ]),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_error!, style: const TextStyle(color: kBad)),
                  ),
              ]))
            else
              card(Text(
                c.isFailed
                    ? 'This recording could not be read. Nothing is lost on your Pendant.'
                    : 'This one is still being written up. Check back in a minute.',
                style: const TextStyle(color: kMuted),
              )),
            const SizedBox(height: 12),
            if (c.lines.isEmpty)
              card(const Text('No words were found in this recording.', style: TextStyle(color: kMuted)))
            else
              card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var i = 0; i < c.lines.length; i++)
                  InkWell(
                    onTap: c.isReady ? () => _jump(c.lines[i]) : null,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: i == now ? kAccentLight : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_mmss(Duration(milliseconds: c.lines[i].offsetMs)),
                            style: const TextStyle(color: kAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                        Text(c.lines[i].text, style: const TextStyle(fontSize: 16)),
                      ]),
                    ),
                  ),
              ])),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: kAccent),
              onPressed: c.isReady ? _shareAudio : null,
              child: const Text('Share or save audio'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: kAccent),
              onPressed: c.lines.isEmpty ? null : _shareText,
              child: const Text('Share transcript'),
            ),
          ],
        ),
      ),
    );
  }

  static String _mmss(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
