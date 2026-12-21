import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/models/song.dart';
import '../../features/cache/presentation/providers/cache_provider.dart';
import '../../features/cadence/presentation/cadence_provider.dart';
import '../../features/library/data/sample_songs.dart';
import '../../features/player/domain/track_selector.dart';

final selectedSongProvider = NotifierProvider<SelectedSongNotifier, Song>(
  SelectedSongNotifier.new,
);

class SelectedSongNotifier extends Notifier<Song> {
  @override
  Song build() => sampleSongs.first;

  void select(Song song) {
    state = song;
  }

  void selectNext() {
    final songs = ref.read(cachedSongsProvider).valueOrNull ?? const <Song>[];
    final next = const TrackSelector().select(
      tracks: songs,
      cadenceSpm: ref.read(cadenceSpmProvider),
      currentItemId: state.itemId,
    );
    if (next != null) state = next;
  }
}
