import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../../../core/domain/models/song.dart';

abstract interface class OfflineAudioPlayer {
  Stream<bool> get playingStream;

  Stream<Object> get errorStream;

  Future<void> play(Song song);

  Future<void> pause();

  Future<void> dispose();
}

class JustAudioOfflinePlayer implements OfflineAudioPlayer {
  JustAudioOfflinePlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  final StreamController<Object> _errors = StreamController<Object>.broadcast();
  String? _currentAudioUri;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<Object> get errorStream => _errors.stream;

  @override
  Future<void> play(Song song) async {
    final audioUri = song.localAudioUri;
    if (audioUri == null) {
      throw StateError('The selected track is not cached on this device.');
    }
    if (_currentAudioUri != audioUri) {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(audioUri)));
      _currentAudioUri = audioUri;
    }
    unawaited(
      _player.play().catchError((Object error, StackTrace stackTrace) {
        _errors.add(error);
      }),
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> dispose() async {
    await _player.dispose();
    await _errors.close();
  }
}
