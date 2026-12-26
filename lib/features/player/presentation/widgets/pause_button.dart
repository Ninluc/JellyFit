import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jellyfit/app/providers/selected_song_provider.dart';
import 'package:jellyfit/features/player/data/offline_audio_player.dart';
import 'package:jellyfit/l10n/app_localizations.dart';

class PauseButton extends ConsumerWidget {

  const PauseButton({required this.player, super.key});

  final OfflineAudioPlayer player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final song = ref.watch(selectedSongProvider);
    final localizations = AppLocalizations.of(context)!;

    return StreamBuilder<bool>(
      stream: player.playingStream,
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
                await player.pause();
              } else {
                await player.play(song);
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
    );
  }
}