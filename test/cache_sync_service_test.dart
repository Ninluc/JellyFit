import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/core/domain/models/song.dart';
import 'package:jellyfit/features/cache/data/cache_audio_file_store.dart';
import 'package:jellyfit/features/cache/data/cache_database.dart';
import 'package:jellyfit/features/cache/data/drift_cache_repository.dart';
import 'package:jellyfit/features/cache/domain/audio_file_store.dart';
import 'package:jellyfit/features/cache/domain/bpm_metadata.dart';
import 'package:jellyfit/features/cache/domain/cache_repository.dart';
import 'package:jellyfit/features/cache/domain/cache_sync_service.dart';
import 'package:jellyfit/features/settings/data/jellyfin_settings_client.dart';
import 'package:jellyfit/features/settings/data/audiomuse_settings_client.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

void main() {
  const settings = JellyfinSettings(
    serverUrl: 'https://jellyfin.example.com',
    apiKey: 'secret',
    userId: 'user-id',
    musicLibraryId: 'music-library',
    cacheLocation: '/unused',
    maximumCachedTracks: 20,
  );
  const firstSong = Song(
    itemId: 'first',
    title: 'First',
    artist: 'Artist',
    album: 'Album',
    duration: '3:00',
    bpm: 120,
    audioExtension: 'mp3',
  );
  const secondSong = Song(
    itemId: 'second',
    title: 'Second',
    artist: 'Artist',
    album: 'Album',
    duration: '4:00',
    audioExtension: 'flac',
  );

  test('Jellyfin BPM takes priority when both sources report a tempo', () {
    expect(resolveTrackBpm(jellyfinBpm: 120, audioMuseBpm: 88), 120);
    expect(resolveTrackBpm(jellyfinBpm: null, audioMuseBpm: 144), 144);
  });

  test(
    'Drift cache repository persists only completed offline track metadata',
    () async {
      final database = CacheDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() => database.close());
      final repository = DriftCacheRepository(database);

      await repository.saveCompletedSong(
        song: firstSong.copyWithUri('file:///cache/first.mp3'),
        libraryId: settings.musicLibraryId,
        downloadedAt: DateTime.utc(2026, 1, 1),
      );

      expect(await repository.cachedItemIds(), {'first'});
      final rows = await repository.cachedSongsOldestFirst();
      expect(rows.single.song.bpm, 120);
      expect(rows.single.song.localAudioUri, 'file:///cache/first.mp3');
      expect(rows.single.libraryId, settings.musicLibraryId);
    },
  );

  test('an interrupted file write leaves no completed audio file', () async {
    final tempDirectory = await Directory.systemTemp.createTemp('jellyfit-');
    addTearDown(() => tempDirectory.delete(recursive: true));
    final store = CacheAudioFileStore();

    await expectLater(
      store.saveStream(
        cacheLocation: tempDirectory.path,
        itemId: firstSong.itemId,
        extension: 'mp3',
        bytes: Stream.value([1, 2, 3]),
        expectedBytes: 4,
      ),
      throwsA(isA<FormatException>()),
    );

    expect(await tempDirectory.list().toList(), isEmpty);
  });

  test(
    'Wi-Fi-only sync defers on mobile data without contacting Jellyfin',
    () async {
      final source = _FakeJellyfinClient([firstSong]);
      final service = _service(
        source: source,
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: false),
      );

      final result = await service.synchronize(
        settings: settings.copyWith(wifiOnlySync: true),
        onProgress: (_, _) {},
      );

      expect(result.status, CacheSyncStatus.deferredWifi);
      expect(source.libraryRequests, 0);
      expect(source.downloadRequests, 0);
    },
  );

  test(
    'cache synchronization retains good downloads after a partial failure',
    () async {
      final repository = _MemoryCacheRepository();
      final fileStore = _MemoryAudioFileStore()..failedItemId = 'second';
      final service = _service(
        source: _FakeJellyfinClient([firstSong, secondSong])
          ..failedItemId = 'second',
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
        repository: repository,
        fileStore: fileStore,
      );

      final progress = <(int, int)>[];
      final result = await service.synchronize(
        settings: settings,
        onProgress: (completed, total) => progress.add((completed, total)),
      );

      expect(result.status, CacheSyncStatus.partialFailure);
      expect(result.completed, 2);
      expect(result.total, 2);
      expect((await repository.cachedItemIds()), {'first'});
      expect(progress, [(0, 2), (1, 2), (2, 2)]);
    },
  );

  test('oldest downloaded track is evicted even when offline', () async {
    final repository = _MemoryCacheRepository()
      ..seed(
        firstSong.copyWithUri('file:///cache/first.mp3'),
        DateTime.utc(2026, 1, 1),
      )
      ..seed(
        secondSong.copyWithUri('file:///cache/second.flac'),
        DateTime.utc(2026, 1, 2),
      )
      ..seed(
        const Song(
          itemId: 'third',
          title: 'Third',
          artist: 'Artist',
          album: 'Album',
          duration: '2:00',
        ).copyWithUri('file:///cache/third.audio'),
        DateTime.utc(2026, 1, 3),
      );
    final fileStore = _MemoryAudioFileStore();
    final service = _service(
      source: _FakeJellyfinClient([]),
      network: _FakeNetwork(networkAvailable: false, wifiAvailable: false),
      repository: repository,
      fileStore: fileStore,
    );

    final result = await service.synchronize(
      settings: settings.copyWith(maximumCachedTracks: 2),
      onProgress: (_, _) {},
    );

    expect(result.status, CacheSyncStatus.deferredOffline);
    expect(fileStore.deletedUris, ['file:///cache/first.mp3']);
    expect(await repository.cachedItemIds(), {'second', 'third'});
  });

  test('a completed row with missing audio is downloaded again', () async {
    final repository = _MemoryCacheRepository()
      ..seed(
        firstSong.copyWithUri('file:///removed/first.mp3'),
        DateTime.utc(2026, 1, 1),
      );
    final fileStore = _MemoryAudioFileStore()
      ..unavailableUris.add('file:///removed/first.mp3');
    final source = _FakeJellyfinClient([firstSong]);
    final service = _service(
      source: source,
      network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
      repository: repository,
      fileStore: fileStore,
    );

    final result = await service.synchronize(
      settings: settings,
      onProgress: (_, _) {},
    );

    expect(result.status, CacheSyncStatus.succeeded);
    expect(source.downloadRequests, 1);
    expect(
      (await repository.cachedSongsOldestFirst()).single.song.localAudioUri,
      'file:///cache/first.mp3',
    );
  });

  test(
    'AudioMuse BPM fills Jellyfin gaps but never overrides Jellyfin BPM',
    () async {
      final repository = _MemoryCacheRepository();
      final audioMuse = _FakeAudioMuseClient({'first': 88, 'second': 132});
      final service = _service(
        source: _FakeJellyfinClient([firstSong, secondSong]),
        audioMuse: audioMuse,
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
        repository: repository,
      );

      final result = await service.synchronize(
        settings: settings.copyWith(
          audioMuse: const AudioMuseSettings(
            serverUrl: 'https://audiomuse.example.com',
          ),
        ),
        onProgress: (_, _) {},
      );

      final records = await repository.cachedSongsOldestFirst();
      expect(result.status, CacheSyncStatus.succeeded);
      expect(records.map((record) => record.song.bpm).toList(), [120, 132]);
      expect(audioMuse.requestedIds, ['second']);
    },
  );

  test(
    'refreshes cached BPM metadata without changing audio or download time',
    () async {
      final downloadedAt = DateTime.utc(2025, 1, 2);
      final repository = _MemoryCacheRepository()
        ..seed(firstSong.copyWithUri('file:///cache/first.mp3'), downloadedAt);
      final fileStore = _MemoryAudioFileStore();
      final source = _FakeJellyfinClient([
        const Song(
          itemId: 'first',
          title: 'Updated title',
          artist: 'Updated artist',
          album: 'Updated album',
          duration: '3:05',
          bpm: 124,
          audioExtension: 'mp3',
        ),
      ]);
      final service = _service(
        source: source,
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
        repository: repository,
        fileStore: fileStore,
      );

      final result = await service.synchronize(
        settings: settings,
        onProgress: (_, _) {},
      );

      final record = (await repository.cachedSongsOldestFirst()).single;
      expect(result.status, CacheSyncStatus.succeeded);
      expect(record.song.title, 'Updated title');
      expect(record.song.bpm, 124);
      expect(record.song.localAudioUri, 'file:///cache/first.mp3');
      expect(record.downloadedAt, downloadedAt);
      expect(source.downloadRequests, 0);
    },
  );

  test(
    'AudioMuse failure keeps Jellyfin caching successful and reports partial status',
    () async {
      final repository = _MemoryCacheRepository();
      final audioMuse = _FakeAudioMuseClient(const {})..fail = true;
      final service = _service(
        source: _FakeJellyfinClient([secondSong]),
        audioMuse: audioMuse,
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
        repository: repository,
      );

      final result = await service.synchronize(
        settings: settings.copyWith(
          audioMuse: const AudioMuseSettings(
            serverUrl: 'https://audiomuse.example.com',
          ),
        ),
        onProgress: (_, _) {},
      );

      expect(result.status, CacheSyncStatus.partialFailure);
      expect(result.errorCode, 'audiomuse');
      expect(await repository.cachedItemIds(), {'second'});
      expect(
        (await repository.cachedSongsOldestFirst()).single.song.bpm,
        isNull,
      );
    },
  );

  test(
    'AudioMuse outage preserves BPM already cached for offline playback',
    () async {
      final repository = _MemoryCacheRepository()
        ..seed(
          const Song(
            itemId: 'first',
            title: 'First',
            artist: 'Artist',
            album: 'Album',
            duration: '3:00',
            bpm: 117,
          ).copyWithUri('file:///cache/first.mp3'),
          DateTime.utc(2025, 1, 2),
        );
      final service = _service(
        source: _FakeJellyfinClient([
          const Song(
            itemId: 'first',
            title: 'First',
            artist: 'Artist',
            album: 'Album',
            duration: '3:00',
          ),
        ]),
        audioMuse: _FakeAudioMuseClient(const {})..fail = true,
        network: _FakeNetwork(networkAvailable: true, wifiAvailable: true),
        repository: repository,
      );

      await service.synchronize(
        settings: settings.copyWith(
          audioMuse: const AudioMuseSettings(
            serverUrl: 'https://audiomuse.example.com',
          ),
        ),
        onProgress: (_, _) {},
      );

      expect((await repository.cachedSongsOldestFirst()).single.song.bpm, 117);
    },
  );
}

extension on Song {
  Song copyWithUri(String audioUri) {
    return Song(
      itemId: itemId,
      title: title,
      artist: artist,
      album: album,
      duration: duration,
      durationSeconds: durationSeconds,
      bpm: bpm,
      audioExtension: audioExtension,
      localAudioUri: audioUri,
    );
  }
}

CacheSyncService _service({
  required _FakeJellyfinClient source,
  required _FakeNetwork network,
  _FakeAudioMuseClient? audioMuse,
  CacheRepository? repository,
  AudioFileStore? fileStore,
}) {
  return CacheSyncService(
    cacheRepository: repository ?? _MemoryCacheRepository(),
    jellyfinClient: source,
    audioMuseClient: audioMuse ?? _FakeAudioMuseClient(const {}),
    audioFileStore: fileStore ?? _MemoryAudioFileStore(),
    networkMonitor: network,
  );
}

class _FakeNetwork implements CacheNetworkMonitor {
  const _FakeNetwork({
    required this.networkAvailable,
    required this.wifiAvailable,
  });

  final bool networkAvailable;
  final bool wifiAvailable;

  @override
  Future<bool> hasNetwork() async => networkAvailable;

  @override
  Future<bool> hasWifi() async => wifiAvailable;
}

class _FakeJellyfinClient extends JellyfinSettingsClient {
  _FakeJellyfinClient(this.songs) : super(dio: Dio());

  final List<Song> songs;
  String? failedItemId;
  int libraryRequests = 0;
  int downloadRequests = 0;

  @override
  Future<List<Song>> getMusicTracks(
    JellyfinSettings settings, {
    List<String>? itemIds,
  }) async {
    libraryRequests++;
    return songs;
  }

  @override
  Future<JellyfinAudioDownload> downloadTrack(
    JellyfinSettings settings,
    String itemId,
    CancelToken cancelToken,
  ) async {
    downloadRequests++;
    if (failedItemId == itemId) throw const HttpException('Download failed');
    return JellyfinAudioDownload(
      bytes: Stream.value([1, 2, 3]),
      contentLength: 3,
    );
  }
}

class _FakeAudioMuseClient extends AudioMuseSettingsClient {
  _FakeAudioMuseClient(this.bpms) : super(dio: Dio());

  final Map<String, int> bpms;
  final List<String> requestedIds = [];
  bool fail = false;

  @override
  Future<Map<String, int>> getBpms(
    AudioMuseSettings settings,
    Iterable<String> itemIds,
  ) async {
    requestedIds.addAll(itemIds);
    if (fail) throw const HttpException('AudioMuse request failed');
    return {
      for (final id in itemIds)
        if (bpms.containsKey(id)) id: bpms[id]!,
    };
  }
}

class _MemoryAudioFileStore implements AudioFileStore {
  final Map<String, List<int>> files = {};
  final List<String> deletedUris = [];
  final Set<String> unavailableUris = {};
  String? failedItemId;

  @override
  Future<String> saveStream({
    required String cacheLocation,
    required String itemId,
    required String extension,
    required Stream<List<int>> bytes,
    required int? expectedBytes,
  }) async {
    if (failedItemId == itemId) throw const FileSystemException('Write failed');
    final data = <int>[];
    await for (final chunk in bytes) {
      data.addAll(chunk);
    }
    if (data.isEmpty ||
        (expectedBytes != null && data.length != expectedBytes)) {
      throw const FormatException('Invalid download size.');
    }
    final uri = 'file:///cache/$itemId.$extension';
    files[uri] = data;
    return uri;
  }

  @override
  Future<void> delete(String audioUri) async {
    deletedUris.add(audioUri);
    files.remove(audioUri);
  }

  @override
  Future<bool> exists(String audioUri) async {
    return !unavailableUris.contains(audioUri) &&
        !deletedUris.contains(audioUri);
  }
}

class _MemoryCacheRepository implements CacheRepository {
  final Map<String, CachedSongRecord> records = {};

  void seed(Song song, DateTime downloadedAt) {
    records[song.itemId] = CachedSongRecord(
      song: song,
      libraryId: 'music-library',
      downloadedAt: downloadedAt,
    );
  }

  @override
  Stream<List<Song>> watchCachedSongs() {
    return Stream.value(records.values.map((record) => record.song).toList());
  }

  @override
  Future<Set<String>> cachedItemIds() async => records.keys.toSet();

  @override
  Future<void> saveCompletedSong({
    required Song song,
    required String libraryId,
    required DateTime downloadedAt,
  }) async {
    records[song.itemId] = CachedSongRecord(
      song: song,
      libraryId: libraryId,
      downloadedAt: downloadedAt,
    );
  }

  @override
  Future<List<CachedSongRecord>> cachedSongsOldestFirst() async {
    return oldestFirst(records.values.toList());
  }

  @override
  Future<void> removeCachedSong(String itemId) async {
    records.remove(itemId);
  }
}
