import 'package:just_audio/just_audio.dart';

/// The little bit of audio playing the app needs. Behind an interface so the
/// screens can be tested without a phone.
abstract class AudioPort {
  Stream<Duration> get position;
  Stream<bool> get playing;
  Duration? get duration;
  Future<void> load(String filePath);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);
  Future<void> dispose();
}

class JustAudioPort implements AudioPort {
  final AudioPlayer _p = AudioPlayer();

  @override
  Stream<Duration> get position => _p.positionStream;
  @override
  Stream<bool> get playing => _p.playingStream;
  @override
  Duration? get duration => _p.duration;
  @override
  Future<void> load(String filePath) => _p.setFilePath(filePath);
  @override
  Future<void> play() => _p.play();
  @override
  Future<void> pause() => _p.pause();
  @override
  Future<void> seek(Duration to) => _p.seek(to);
  @override
  Future<void> dispose() => _p.dispose();
}
