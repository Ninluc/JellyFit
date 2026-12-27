import 'package:drift/drift.dart';

import '../../../core/domain/models/song.dart';
import '../domain/cache_repository.dart';
import 'cache_database.dart';

class DriftCacheRepository implements CacheRepository {
  const DriftCacheRepository(this._database);

  final CacheDatabase _database;

  @override
  Stream<List<Song>> watchCachedSongs() {
    final query = _database.select(_database.cachedTracks)
      ..where((track) => track.completed.equals(true))
      ..orderBy([(track) => OrderingTerm.asc(track.title)]);
    return query.watch().map((rows) => rows.map(_toSong).toList());
  }

  @override
  Future<Set<String>> cachedItemIds() async {
    final rows = await (_database.select(
      _database.cachedTracks,
    )..where((track) => track.completed.equals(true))).get();
    return rows.map((row) => row.itemId).toSet();
  }

  @override
  Future<void> saveCompletedSong({
    required Song song,
    required String libraryId,
    required DateTime downloadedAt,
  }) async {
    final audioUri = song.localAudioUri;
    if (audioUri == null) {
      throw StateError('A cached track must have a completed audio URI.');
    }
    await _database
        .into(_database.cachedTracks)
        .insertOnConflictUpdate(
          CachedTracksCompanion.insert(
            itemId: song.itemId,
            libraryId: libraryId,
            title: song.title,
            artist: song.artist,
            album: song.album,
            duration: song.duration,
            durationSeconds: Value(song.durationSeconds),
            bpm: Value(song.bpm),
            localAudioUri: audioUri,
            localArtworkUri: Value(song.localArtworkUri),
            downloadedAtMicros: downloadedAt.microsecondsSinceEpoch,
            completed: const Value(true),
          ),
        );
  }

  @override
  Future<List<CachedSongRecord>> cachedSongsOldestFirst() async {
    final rows = await (_database.select(
      _database.cachedTracks,
    )..where((track) => track.completed.equals(true))).get();
    return oldestFirst(
      rows
          .map(
            (row) => CachedSongRecord(
              song: _toSong(row),
              libraryId: row.libraryId,
              downloadedAt: DateTime.fromMicrosecondsSinceEpoch(
                row.downloadedAtMicros,
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> removeCachedSong(String itemId) async {
    await (_database.delete(
      _database.cachedTracks,
    )..where((track) => track.itemId.equals(itemId))).go();
  }

  Song _toSong(CachedTrack row) {
    return Song(
      itemId: row.itemId,
      title: row.title,
      artist: row.artist,
      album: row.album,
      duration: row.duration,
      durationSeconds: row.durationSeconds,
      bpm: row.bpm,
      localAudioUri: row.localAudioUri,
      localArtworkUri: row.localArtworkUri,
    );
  }
}
