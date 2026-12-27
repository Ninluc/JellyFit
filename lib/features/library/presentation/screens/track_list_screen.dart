import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_screen.dart';
import '../../../../app/providers/app_screen_provider.dart';
import '../../../../app/providers/selected_song_provider.dart';
import '../../../../core/domain/models/song.dart';
import '../../../../features/cache/presentation/providers/cache_provider.dart';
import '../../../../features/player/presentation/providers/offline_audio_player_provider.dart';
import '../../../../features/settings/presentation/providers/settings_provider.dart';
import '../../../../l10n/app_localizations.dart';

class TrackListScreen extends ConsumerStatefulWidget {
  const TrackListScreen({super.key});

  @override
  ConsumerState<TrackListScreen> createState() => _TrackListScreenState();
}

class _TrackListScreenState extends ConsumerState<TrackListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final cachedSongs = ref.watch(cachedSongsProvider);
    final settingsState = ref.watch(settingsProvider);

    return CustomScrollView(
      key: const ValueKey('track-list-screen'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                localizations.yourMusic,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('track-search'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: localizations.searchTracks,
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: localizations.clearSearch,
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              cachedSongs.when(
                loading: () => Text(localizations.loadingCachedTracks),
                error: (_, _) => Text(
                  localizations.cacheLoadFailed,
                  style: TextStyle(color: colors.error),
                ),
                data: (songs) => Text(
                  localizations.cachedTrackCount(songs.length),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ]),
          ),
        ),
        cachedSongs.when(
          loading: () => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                localizations.cacheLoadFailed,
                style: TextStyle(color: colors.error),
              ),
            ),
          ),
          data: (songs) {
            final sortedSongs = [...songs]
              ..sort(
                (a, b) =>
                    a.title.toLowerCase().compareTo(b.title.toLowerCase()),
              );
            final query = _query.trim().toLowerCase();
            final filteredSongs = query.isEmpty
                ? sortedSongs
                : sortedSongs.where((song) {
                    return song.title.toLowerCase().contains(query) ||
                        song.artist.toLowerCase().contains(query) ||
                        song.album.toLowerCase().contains(query);
                  }).toList();

            if (songs.isEmpty) {
              final libraryName =
                  settingsState.value?.settings.musicLibraryName ?? '';
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        localizations.noCachedTracksInLibrary(libraryName),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const ValueKey('sync-cache'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        onPressed: () =>
                            ref.read(cacheSyncProvider.notifier).synchronize(),
                        icon: const Icon(Icons.sync_rounded),
                        label: Text(localizations.syncCache),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (filteredSongs.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(localizations.noSearchResults)),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.builder(
                itemCount: filteredSongs.length,
                itemBuilder: (context, index) {
                  final song = filteredSongs[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SongTile(
                      song: song,
                      index: index,
                      onTap: () async {
                        ref.read(selectedSongProvider.notifier).select(song);
                        ref
                            .read(appScreenProvider.notifier)
                            .show(AppScreen.nowPlaying);
                        if (song.isCached) {
                          try {
                            await ref
                                .read(offlineAudioPlayerProvider)
                                .play(song);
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
                  );
                },
              ),
            );
          },
        ),
      ],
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: song.localArtworkUri != null
                      ? Builder(
                    builder: (context) {
                      final file = File(song.localArtworkUri!);
                      return Image.file(
                        file,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.broken_image, color: Colors.red),
                          );
                        },
                      );
                    },
                  )
                      : Container(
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (song.bpm != null) ...[
                      Text(
                        '${song.bpm} BPM',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      song.duration,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
