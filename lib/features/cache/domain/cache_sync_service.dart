import 'package:dio/dio.dart';

import '../../../core/domain/models/song.dart';
import '../../settings/data/audiomuse_settings_client.dart';
import '../../settings/data/jellyfin_settings_client.dart';
import '../../settings/domain/jellyfin_settings.dart';
import 'audio_file_store.dart';
import 'bpm_metadata.dart';
import 'cache_repository.dart';

enum CacheSyncStatus {
  idle,
  running,
  deferredOffline,
  deferredWifi,
  configurationRequired,
  succeeded,
  partialFailure,
  failed,
}

class CacheSyncResult {
  const CacheSyncResult({
    required this.status,
    required this.completed,
    required this.total,
    this.errorCode,
  });

  final CacheSyncStatus status;
  final int completed;
  final int total;
  final String? errorCode;
}

abstract interface class CacheSynchronizer {
  Future<CacheSyncResult> synchronize({
    required JellyfinSettings settings,
    required void Function(int completed, int total) onProgress,
  });
}

abstract interface class CacheNetworkMonitor {
  Future<bool> hasNetwork();

  Future<bool> hasWifi();
}

class CacheSyncService implements CacheSynchronizer {
  const CacheSyncService({
    required CacheRepository cacheRepository,
    required JellyfinSettingsClient jellyfinClient,
    required AudioMuseSettingsClient audioMuseClient,
    required AudioFileStore audioFileStore,
    required CacheNetworkMonitor networkMonitor,
  }) : _cacheRepository = cacheRepository,
       _jellyfinClient = jellyfinClient,
       _audioMuseClient = audioMuseClient,
       _audioFileStore = audioFileStore,
       _networkMonitor = networkMonitor;

  final CacheRepository _cacheRepository;
  final JellyfinSettingsClient _jellyfinClient;
  final AudioMuseSettingsClient _audioMuseClient;
  final AudioFileStore _audioFileStore;
  final CacheNetworkMonitor _networkMonitor;

  @override
  Future<CacheSyncResult> synchronize({
    required JellyfinSettings settings,
    required void Function(int completed, int total) onProgress,
  }) async {
    final validationErrors = JellyfinSettingsValidator.validate(settings);
    if (validationErrors.isNotEmpty) {
      return const CacheSyncResult(
        status: CacheSyncStatus.configurationRequired,
        completed: 0,
        total: 0,
      );
    }

    try {
      if (!await _networkMonitor.hasNetwork()) {
        return CacheSyncResult(
          status: CacheSyncStatus.deferredOffline,
          completed: 0,
          total: 0,
        );
      }
      if (settings.wifiOnlySync && !await _networkMonitor.hasWifi()) {
        return CacheSyncResult(
          status: CacheSyncStatus.deferredWifi,
          completed: 0,
          total: 0,
        );
      }
    } catch (_) {
      return const CacheSyncResult(
        status: CacheSyncStatus.failed,
        completed: 0,
        total: 0,
        errorCode: 'network',
      );
    }

    List<Song> discoveredSongs;
    try {
      discoveredSongs = await _jellyfinClient.getMusicTracks(settings);
    } catch (_) {
      return CacheSyncResult(
        status: CacheSyncStatus.failed,
        completed: 0,
        total: 0,
        errorCode: 'server',
      );
    }

    Map<String, CachedSongRecord> cachedRecords;
    try {
      cachedRecords = await _availableCachedRecords();
    } catch (_) {
      return const CacheSyncResult(
        status: CacheSyncStatus.failed,
        completed: 0,
        total: 0,
        errorCode: 'storage',
      );
    }
    final missingBpmIds = discoveredSongs
        .where(
          (song) =>
              song.bpm == null && cachedRecords[song.itemId]?.song.bpm == null,
        )
        .map((song) => song.itemId)
        .toList();
    final failureCodes = <String>[];
    var audiomuseFailed = false;
    var audiomuseBpms = const <String, int>{};
    if (settings.audioMuse.serverUrl.trim().isNotEmpty &&
        missingBpmIds.isNotEmpty) {
      try {
        audiomuseBpms = await _audioMuseClient.getBpms(
          settings.audioMuse,
          missingBpmIds,
        );
      } catch (_) {
        audiomuseFailed = true;
      }
    }

    final enrichedSongs = discoveredSongs.map((song) {
      final bpm = resolveTrackBpm(
        jellyfinBpm: song.bpm,
        audioMuseBpm:
            audiomuseBpms[song.itemId] ?? cachedRecords[song.itemId]?.song.bpm,
      );
      return bpm == null ? song : _withBpm(song, bpm);
    }).toList();

    for (final song in enrichedSongs) {
      final cachedRecord = cachedRecords[song.itemId];
      if (cachedRecord == null) continue;
      try {
        await _cacheRepository.saveCompletedSong(
          song: _withAudioUri(song, cachedRecord.song.localAudioUri!),
          libraryId: settings.musicLibraryId,
          downloadedAt: cachedRecord.downloadedAt,
        );
      } catch (_) {
        failureCodes.add('cache');
      }
    }

    final uncachedSongs = enrichedSongs
        .where((song) => !cachedRecords.containsKey(song.itemId))
        .toList();
    var completed = 0;
    onProgress(completed, uncachedSongs.length);

    for (final song in uncachedSongs) {
      String? audioUri;
      var failureCode = 'download';
      try {
        final download = await _jellyfinClient.downloadTrack(
          settings,
          song.itemId,
          CancelToken(),
        );
        failureCode = 'storage';
        audioUri = await _audioFileStore.saveStream(
          cacheLocation: settings.cacheLocation,
          itemId: song.itemId,
          extension: song.audioExtension ?? '',
          bytes: download.bytes,
          expectedBytes: download.contentLength,
        );
        failureCode = 'cache';
        await _cacheRepository.saveCompletedSong(
          song: _withAudioUri(song, audioUri),
          libraryId: settings.musicLibraryId,
          downloadedAt: DateTime.now(),
        );
      } on FormatException {
        failureCodes.add('download');
        if (audioUri != null) {
          await _audioFileStore.delete(audioUri);
        }
      } catch (_) {
        failureCodes.add(failureCode);
        if (audioUri != null) {
          await _audioFileStore.delete(audioUri);
        }
      } finally {
        completed++;
        onProgress(completed, uncachedSongs.length);
      }
    }

    if (audiomuseFailed) failureCodes.add('audiomuse');

    return CacheSyncResult(
      status: failureCodes.isEmpty
          ? CacheSyncStatus.succeeded
          : CacheSyncStatus.partialFailure,
      completed: completed,
      total: uncachedSongs.length,
      errorCode: failureCodes.isEmpty ? null : failureCodes.first,
    );
  }

  Future<Map<String, CachedSongRecord>> _availableCachedRecords() async {
    final cachedSongs = await _cacheRepository.cachedSongsOldestFirst();
    final availableRecords = <String, CachedSongRecord>{};
    for (final record in cachedSongs) {
      final audioUri = record.song.localAudioUri;
      if (audioUri != null && await _audioFileStore.exists(audioUri)) {
        availableRecords[record.song.itemId] = record;
      } else {
        await _cacheRepository.removeCachedSong(record.song.itemId);
      }
    }
    return availableRecords;
  }

  Song _withBpm(Song song, int bpm) {
    return Song(
      itemId: song.itemId,
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration,
      durationSeconds: song.durationSeconds,
      bpm: bpm,
      audioExtension: song.audioExtension,
      localAudioUri: song.localAudioUri,
    );
  }

  Song _withAudioUri(Song song, String audioUri) {
    return Song(
      itemId: song.itemId,
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration,
      durationSeconds: song.durationSeconds,
      bpm: song.bpm,
      audioExtension: song.audioExtension,
      localAudioUri: audioUri,
    );
  }
}
