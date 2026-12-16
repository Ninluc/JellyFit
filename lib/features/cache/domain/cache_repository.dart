import '../../../core/domain/models/song.dart';

abstract interface class CacheRepository {
  Stream<List<Song>> watchCachedSongs();

  Future<Set<String>> cachedItemIds();

  Future<void> saveCompletedSong({
    required Song song,
    required String libraryId,
    required DateTime downloadedAt,
  });

  Future<List<CachedSongRecord>> cachedSongsOldestFirst();

  Future<void> removeCachedSong(String itemId);
}

class CachedSongRecord {
  const CachedSongRecord({
    required this.song,
    required this.libraryId,
    required this.downloadedAt,
  });

  final Song song;
  final String libraryId;
  final DateTime downloadedAt;
}

List<CachedSongRecord> oldestFirst(List<CachedSongRecord> records) {
  final sorted = [...records]
    ..sort((left, right) {
      final downloadedAt = left.downloadedAt.compareTo(right.downloadedAt);
      return downloadedAt != 0
          ? downloadedAt
          : left.song.itemId.compareTo(right.song.itemId);
    });
  return sorted;
}
