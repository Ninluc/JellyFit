import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'app/jellyfit_app.dart';
import 'features/cache/data/cache_audio_file_store.dart';
import 'features/cache/data/cache_database.dart';
import 'features/cache/data/drift_cache_repository.dart';
import 'features/cache/domain/cache_sync_service.dart';
import 'features/cache/presentation/providers/cache_provider.dart';
import 'features/settings/data/audiomuse_settings_client.dart';
import 'features/settings/data/jellyfin_settings_client.dart';
import 'features/settings/data/settings_repository.dart';

const _dailySyncTask = 'jellyfit.daily-jellyfin-sync';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != _dailySyncTask) return true;

    final database = CacheDatabase();
    try {
      final settingsRepository = SettingsRepository();
      final settings = await settingsRepository.load();
      final service = CacheSyncService(
        cacheRepository: DriftCacheRepository(database),
        jellyfinClient: JellyfinSettingsClient(),
        audioMuseClient: AudioMuseSettingsClient(),
        audioFileStore: CacheAudioFileStore(),
        networkMonitor: ConnectivityCacheNetworkMonitor(),
      );
      await service.synchronize(settings: settings, onProgress: (_, _) {});
      return true;
    } catch (_) {
      return false;
    } finally {
      await database.close();
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    _dailySyncTask,
    _dailySyncTask,
    frequency: const Duration(hours: 24),
    initialDelay: const Duration(hours: 1),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
  runApp(const ProviderScope(child: JellyFitApp()));
}
