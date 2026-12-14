import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/models/song.dart';
import '../../features/library/data/sample_songs.dart';

final selectedSongProvider = NotifierProvider<SelectedSongNotifier, Song>(
  SelectedSongNotifier.new,
);

class SelectedSongNotifier extends Notifier<Song> {
  @override
  Song build() => sampleSongs.first;

  void select(Song song) {
    state = song;
  }
}
