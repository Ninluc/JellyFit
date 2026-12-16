import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/models/song.dart';
import '../../data/cache_audio_file_store.dart';
import '../../data/cache_database.dart';
import '../../data/drift_cache_repository.dart';
import '../../domain/audio_file_store.dart';
import '../../domain/cache_repository.dart';
import '../../domain/cache_sync_service.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

final cacheDatabaseProvider = Provider<CacheDatabase>((ref) {
  final database = CacheDatabase();
  ref.onDispose(database.close);
  return database;
});

final cacheRepositoryProvider = Provider<CacheRepository>((ref) {
  return DriftCacheRepository(ref.watch(cacheDatabaseProvider));
});

final audioFileStoreProvider = Provider<AudioFileStore>((ref) {
  return CacheAudioFileStore();
});

final cacheNetworkMonitorProvider = Provider<CacheNetworkMonitor>((ref) {
  return ConnectivityCacheNetworkMonitor();
});

final cacheSyncServiceProvider = Provider<CacheSynchronizer>((ref) {
  return CacheSyncService(
    cacheRepository: ref.watch(cacheRepositoryProvider),
    jellyfinClient: ref.watch(jellyfinSettingsClientProvider),
    audioMuseClient: ref.watch(audioMuseSettingsClientProvider),
    audioFileStore: ref.watch(audioFileStoreProvider),
    networkMonitor: ref.watch(cacheNetworkMonitorProvider),
  );
});

final cachedSongsProvider = StreamProvider<List<Song>>((ref) {
  return ref.watch(cacheRepositoryProvider).watchCachedSongs();
});

final cacheSyncProvider = NotifierProvider<CacheSyncNotifier, CacheSyncResult>(
  CacheSyncNotifier.new,
);

class ConnectivityCacheNetworkMonitor implements CacheNetworkMonitor {
  ConnectivityCacheNetworkMonitor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<List<ConnectivityResult>> _results() {
    return _connectivity.checkConnectivity();
  }

  @override
  Future<bool> hasNetwork() async {
    final results = await _results();
    return results.any((result) => result != ConnectivityResult.none);
  }

  @override
  Future<bool> hasWifi() async {
    final results = await _results();
    return results.contains(ConnectivityResult.wifi);
  }
}

class CacheSyncNotifier extends Notifier<CacheSyncResult> {
  @override
  CacheSyncResult build() {
    return const CacheSyncResult(
      status: CacheSyncStatus.idle,
      completed: 0,
      total: 0,
    );
  }

  void reportSettingsFailure() {
    state = const CacheSyncResult(
      status: CacheSyncStatus.failed,
      completed: 0,
      total: 0,
      errorCode: 'settings',
    );
  }

  Future<void> synchronize() async {
    if (state.status == CacheSyncStatus.running) return;
    final settingsState = ref.read(settingsProvider).value;
    if (settingsState == null) {
      state = const CacheSyncResult(
        status: CacheSyncStatus.configurationRequired,
        completed: 0,
        total: 0,
      );
      return;
    }

    state = const CacheSyncResult(
      status: CacheSyncStatus.running,
      completed: 0,
      total: 0,
    );

    try {
      state = await ref
          .read(cacheSyncServiceProvider)
          .synchronize(
            settings: settingsState.settings,
            onProgress: (completed, total) {
              state = CacheSyncResult(
                status: CacheSyncStatus.running,
                completed: completed,
                total: total,
              );
            },
          );
    } catch (_) {
      state = const CacheSyncResult(
        status: CacheSyncStatus.failed,
        completed: 0,
        total: 0,
        errorCode: 'unexpected',
      );
    }
  }
}
