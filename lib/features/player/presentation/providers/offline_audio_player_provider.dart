import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/offline_audio_player.dart';

final offlineAudioPlayerProvider = Provider<OfflineAudioPlayer>((ref) {
  final player = JustAudioOfflinePlayer();
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
});

final offlineAudioErrorsProvider = StreamProvider<Object>((ref) {
  return ref.watch(offlineAudioPlayerProvider).errorStream;
});
