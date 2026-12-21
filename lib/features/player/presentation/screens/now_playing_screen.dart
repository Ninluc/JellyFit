import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/selected_song_provider.dart';
import '../../../../features/player/presentation/providers/offline_audio_player_provider.dart';
import '../../../../l10n/app_localizations.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final song = ref.watch(selectedSongProvider);
    final audioPlayer = ref.watch(offlineAudioPlayerProvider);
    ref.listen(offlineAudioErrorsProvider, (previous, next) {
      next.whenData((_) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(localizations.cachedPlaybackFailed)),
          );
      });
    });

    return LayoutBuilder(
      key: const ValueKey('now-playing-screen'),
      builder: (context, constraints) {
        final artworkSize = (constraints.maxHeight * 0.38)
            .clamp(120.0, 300.0)
            .toDouble();
        final availableArtworkWidth = constraints.maxWidth - 48;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 44)
                  .clamp(0.0, double.infinity)
                  .toDouble(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SizedBox(
                    width: artworkSize < availableArtworkWidth
                        ? artworkSize
                        : availableArtworkWidth,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFE7F5E9), Color(0xFFBFE4C7)],
                          ),
                          border: Border.all(color: const Color(0xFFD7EBDD)),
                        ),
                        child: Icon(
                          Icons.music_note_rounded,
                          size: 80,
                          color: colors.primary,
                          semanticLabel: localizations.albumArtwork,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  song.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${song.artist} · ${song.album}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (song.bpm != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${song.bpm} BPM',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Semantics(
                  label: localizations.trackProgress('1:24', song.duration),
                  child: ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: 0.4,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: colors.surfaceContainerHighest,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1:24', style: Theme.of(context).textTheme.labelSmall),
                    Text(
                      song.duration,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: localizations.previousTrack,
                      onPressed: () {},
                      icon: const Icon(Icons.skip_previous_rounded),
                      iconSize: 34,
                      constraints: const BoxConstraints(
                        minWidth: 64,
                        minHeight: 64,
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: StreamBuilder<bool>(
                        stream: audioPlayer.playingStream,
                        initialData: false,
                        builder: (context, snapshot) {
                          final isPlaying = snapshot.data ?? false;
                          return IconButton.filled(
                            tooltip: isPlaying
                                ? localizations.pause
                                : localizations.play,
                            onPressed: () async {
                              try {
                                if (isPlaying) {
                                  await audioPlayer.pause();
                                } else {
                                  await audioPlayer.play(song);
                                }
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
                            },
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 42,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    IconButton(
                      tooltip: localizations.nextTrack,
                      onPressed: () async {
                        ref.read(selectedSongProvider.notifier).selectNext();
                        final nextSong = ref.read(selectedSongProvider);
                        try {
                          await audioPlayer.play(nextSong);
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.cachedPlaybackFailed)),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.skip_next_rounded),
                      iconSize: 34,
                      constraints: const BoxConstraints(
                        minWidth: 64,
                        minHeight: 64,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
