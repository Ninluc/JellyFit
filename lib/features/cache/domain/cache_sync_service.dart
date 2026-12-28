import 'dart:io';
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
  })  : _cacheRepository = cacheRepository,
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
    final prereqError = await _checkPrerequisites(settings);
    if (prereqError != null) return prereqError;

    final discoveredSongs = await _fetchDiscoveredSongs(settings);
    if (discoveredSongs == null) {
      return const CacheSyncResult(status: CacheSyncStatus.failed, completed: 0, total: 0, errorCode: 'server');
    }

    final cachedRecords = await _fetchCachedRecords();
    if (cachedRecords == null) {
      return const CacheSyncResult(status: CacheSyncStatus.failed, completed: 0, total: 0, errorCode: 'storage');
    }

    final enrichmentResult = await _enrichSongsWithBpm(discoveredSongs, cachedRecords, settings);

    final updateFailures = await _updateExistingCache(enrichmentResult.songs, cachedRecords, settings);

    final downloadResult = await _downloadAndCacheNewSongs(
      enrichedSongs: enrichmentResult.songs,
      cachedRecords: cachedRecords,
      settings: settings,
      onProgress: onProgress,
    );

    final allFailures = [...updateFailures, ...downloadResult.failureCodes];
    if (enrichmentResult.audiomuseFailed) {
      allFailures.add('audiomuse');
    }

    return CacheSyncResult(
      status: allFailures.isEmpty ? CacheSyncStatus.succeeded : CacheSyncStatus.partialFailure,
      completed: downloadResult.completed,
      total: downloadResult.total,
      errorCode: allFailures.isEmpty ? null : allFailures.first,
    );
  }

  Future<CacheSyncResult?> _checkPrerequisites(JellyfinSettings settings) async {
    if (JellyfinSettingsValidator.validate(settings).isNotEmpty) {
      return const CacheSyncResult(status: CacheSyncStatus.configurationRequired, completed: 0, total: 0);
    }
    try {
      if (await _networkMonitor.hasNetwork() == false) {
        return const CacheSyncResult(status: CacheSyncStatus.deferredOffline, completed: 0, total: 0);
      }
      if (settings.wifiOnlySync && await _networkMonitor.hasWifi() == false) {
        return const CacheSyncResult(status: CacheSyncStatus.deferredWifi, completed: 0, total: 0);
      }
    } catch (_) {
      return const CacheSyncResult(status: CacheSyncStatus.failed, completed: 0, total: 0, errorCode: 'network');
    }
    return null;
  }

  Future<List<Song>?> _fetchDiscoveredSongs(JellyfinSettings settings) async {
    try {
      return await _jellyfinClient.getMusicTracks(settings);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, CachedSongRecord>?> _fetchCachedRecords() async {
    try {
      return await _availableCachedRecords();
    } catch (_) {
      return null;
    }
  }

  Future<({List<Song> songs, bool audiomuseFailed})> _enrichSongsWithBpm(
      List<Song> discoveredSongs,
      Map<String, CachedSongRecord> cachedRecords,
      JellyfinSettings settings,
      ) async {
    final missingBpmSongs = discoveredSongs
        .where((song) => song.bpm == null && cachedRecords[song.itemId]?.song.bpm == null)
        .toList();

    var audiomuseFailed = false;
    var audiomuseBpms = const <String, int>{};

    if (settings.audioMuse.serverUrl.trim().isNotEmpty && missingBpmSongs.isNotEmpty) {
      try {
        audiomuseBpms = await _audioMuseClient.getBpms(
          settings.audioMuse,
          missingBpmSongs,
        );
      } catch (_) {
        audiomuseFailed = true;
      }
    }

    final enrichedSongs = discoveredSongs.map((song) {
      final artistKey = song.artist.toLowerCase().trim();
      final titleKey = song.title.toLowerCase().trim();
      final matchKey = '$artistKey|$titleKey';

      int? audioMuseBpm = audiomuseBpms[matchKey];
      if (audioMuseBpm == null) {
        for (final entry in audiomuseBpms.entries) {
          final amKey = entry.key;
          if (amKey.contains(titleKey) && amKey.contains(artistKey)) {
            audioMuseBpm = entry.value;
            break;
          }
        }
      }

      final bpm = resolveTrackBpm(
        jellyfinBpm: song.bpm,
        audioMuseBpm: audioMuseBpm ?? cachedRecords[song.itemId]?.song.bpm,
      );
      return bpm == null ? song : _withBpm(song, bpm);
    }).toList();

    return (songs: enrichedSongs, audiomuseFailed: audiomuseFailed);
  }

  Future<List<String>> _updateExistingCache(
      List<Song> enrichedSongs,
      Map<String, CachedSongRecord> cachedRecords,
      JellyfinSettings settings,
      ) async {
    final failures = <String>[];
    for (final song in enrichedSongs) {
      final cachedRecord = cachedRecords[song.itemId];
      if (cachedRecord == null) continue;
      try {
        await _cacheRepository.saveCompletedSong(
          song: _withUris(song, cachedRecord.song.localAudioUri, cachedRecord.song.localArtworkUri),
          libraryId: settings.musicLibraryId,
          downloadedAt: cachedRecord.downloadedAt,
        );
      } catch (_) {
        failures.add('cache_update');
      }
    }
    return failures;
  }

  Future<({int completed, int total, List<String> failureCodes})> _downloadAndCacheNewSongs({
    required List<Song> enrichedSongs,
    required Map<String, CachedSongRecord> cachedRecords,
    required JellyfinSettings settings,
    required void Function(int completed, int total) onProgress,
  }) async {
    final uncachedSongs = enrichedSongs.where((song) => cachedRecords.containsKey(song.itemId) == false).toList();
    var completed = 0;
    final failureCodes = <String>[];

    onProgress(0, uncachedSongs.length);

    for (final song in uncachedSongs) {
      final error = await _downloadAndSaveSingleSong(song, settings);
      if (error != null) {
        failureCodes.add(error);
      }
      completed++;
      onProgress(completed, uncachedSongs.length);
    }

    return (completed: completed, total: uncachedSongs.length, failureCodes: failureCodes);
  }

  Future<String?> _downloadAndSaveSingleSong(Song song, JellyfinSettings settings) async {
    String? audioUri;
    String? artworkUri;
    var failureCode = 'download';

    try {
      final download = await _jellyfinClient.downloadTrack(settings, song.itemId, CancelToken());
      failureCode = 'storage';
      audioUri = await _audioFileStore.saveStream(
        cacheLocation: settings.cacheLocation,
        itemId: song.itemId,
        extension: song.audioExtension ?? 'mp3',
        bytes: download.bytes,
        expectedBytes: download.contentLength,
      );

      try {
        final artworkBytes = await _jellyfinClient.downloadArtwork(settings, song.itemId, 'Primary', CancelToken());

        if (artworkBytes.length >= 500) {
          final artworkPath = '${settings.cacheLocation}/${song.itemId}_artwork.jpg';
          final artworkFile = File(artworkPath);
          await artworkFile.parent.create(recursive: true);
          await artworkFile.writeAsBytes(artworkBytes);
          artworkUri = artworkFile.path;
        }
      } catch (_) {
      }

      failureCode = 'cache';
      await _cacheRepository.saveCompletedSong(
        song: _withUris(song, audioUri, artworkUri),
        libraryId: settings.musicLibraryId,
        downloadedAt: DateTime.now(),
      );

      return null;
    } catch (_) {
      if (audioUri != null) {
        await _audioFileStore.delete(audioUri);
      }
      return failureCode;
    }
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
      localArtworkUri: song.localArtworkUri,
    );
  }

  Song _withUris(Song song, String? audioUri, String? artworkUri) {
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
      localArtworkUri: artworkUri,
    );
  }
}