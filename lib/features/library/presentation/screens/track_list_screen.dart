import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_screen.dart';
import '../../../../app/providers/app_screen_provider.dart';
import '../../../../app/providers/selected_song_provider.dart';
import '../../../../core/domain/models/song.dart';
import '../../../../features/cache/domain/cache_sync_service.dart';
import '../../../../features/cache/presentation/providers/cache_provider.dart';
import '../../../../features/player/presentation/providers/offline_audio_player_provider.dart';
import '../../../../l10n/app_localizations.dart';

class TrackListScreen extends ConsumerWidget {
  const TrackListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final cachedSongs = ref.watch(cachedSongsProvider);
    final sync = ref.watch(cacheSyncProvider);

    return ListView(
      key: const ValueKey('track-list-screen'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(
          localizations.yourMusic,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        cachedSongs.when(
          loading: () => Text(localizations.loadingCachedTracks),
          error: (error, stackTrace) => Text(
            localizations.cacheLoadFailed,
            style: TextStyle(color: colors.error),
          ),
          data: (songs) => Text(
            localizations.cachedTrackCount(songs.length),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('sync-cache'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: sync.status == CacheSyncStatus.running
              ? null
              : () => ref.read(cacheSyncProvider.notifier).synchronize(),
          icon: sync.status == CacheSyncStatus.running
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync_rounded),
          label: Text(localizations.syncCache),
        ),
        const SizedBox(height: 10),
        if (sync.status != CacheSyncStatus.idle) ...[
          _SyncStatus(sync: sync),
          const SizedBox(height: 12),
        ],
        cachedSongs.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              localizations.cacheLoadFailed,
              style: TextStyle(color: colors.error),
            ),
          ),
          data: (songs) {
            if (songs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  localizations.noCachedTracks,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              );
            }
            return Column(
              children: [
                for (final (index, song) in songs.indexed) ...[
                  _SongTile(
                    song: song,
                    index: index,
                    onTap: () async {
                      ref.read(selectedSongProvider.notifier).select(song);
                      ref
                          .read(appScreenProvider.notifier)
                          .show(AppScreen.nowPlaying);
                      if (song.isCached) {
                        try {
                          await ref.read(offlineAudioPlayerProvider).play(song);
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  localizations.cachedPlaybackFailed,
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                  if (index != songs.length - 1) const SizedBox(height: 8),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.sync});

  final CacheSyncResult sync;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final message = switch (sync.status) {
      CacheSyncStatus.idle => '',
      CacheSyncStatus.running => localizations.syncProgress(
        sync.completed,
        sync.total,
      ),
      CacheSyncStatus.deferredOffline => localizations.syncDeferredOffline,
      CacheSyncStatus.deferredWifi => localizations.syncDeferredWifi,
      CacheSyncStatus.configurationRequired =>
        localizations.syncNeedsConfiguration,
      CacheSyncStatus.succeeded => localizations.syncFinished,
      CacheSyncStatus.partialFailure => switch (sync.errorCode) {
        'storage' => localizations.syncStorageFailed,
        'download' => localizations.syncDownloadIssues,
        'audiomuse' => localizations.syncAudioMuseFailed,
        _ => localizations.syncPartial,
      },
      CacheSyncStatus.failed => switch (sync.errorCode) {
        'settings' => localizations.syncSettingsFailed,
        'server' => localizations.syncServerFailed,
        'network' => localizations.syncNetworkFailed,
        'cache' || 'storage' => localizations.syncStorageFailed,
        _ => localizations.syncFailed,
      },
    };

    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: sync.status == CacheSyncStatus.failed
                  ? colors.error
                  : colors.onSurfaceVariant,
            ),
          ),
          if (sync.status == CacheSyncStatus.running) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: sync.total == 0 ? null : sync.completed / sync.total,
            ),
          ],
        ],
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  const _SongTile({
    required this.song,
    required this.index,
    required this.onTap,
  });

  final Song song;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: localizations.songAccessibilityLabel(
          song.title,
          song.artist,
          song.album,
          song.duration,
        ),
        child: InkWell(
          key: ValueKey('song-${song.title}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? colors.primaryContainer
                        : const Color(0xFFEAF0EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.music_note_rounded,
                    color: index.isEven
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${song.artist} · ${song.album}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  song.duration,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
