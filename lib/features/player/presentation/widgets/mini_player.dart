import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jellyfit/features/player/presentation/widgets/pause_button.dart';

import '../../../../app/providers/selected_song_provider.dart';
import '../../../../core/domain/models/song.dart';
import '../providers/offline_audio_player_provider.dart';
import '../../../../l10n/app_localizations.dart';

class MiniPlayer extends ConsumerWidget {

  const MiniPlayer({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final song = ref.watch(selectedSongProvider);
    final audioPlayer = ref.watch(offlineAudioPlayerProvider);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE3E9E4))),
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: localizations.openNowPlaying(song.title, song.artist),
                child: InkWell(
                  key: const ValueKey('open-now-playing'),
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _SongSummary(song: song, colors: colors),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
                key: const ValueKey('mini-player-pause'),
                width: 88,
                height: 88,
                child: PauseButton(player: audioPlayer)
            ),
          ],
        ),
      ),
    );
  }
}

class _SongSummary extends StatelessWidget {
  const _SongSummary({required this.song, required this.colors});

  final Song song;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: song.localArtworkUri != null
              ? Image.file(
            File(song.localArtworkUri!),
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.music_note_rounded, color: colors.primary),
              );
            },
          )
              : Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.music_note_rounded, color: colors.primary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${song.artist} · ${song.album}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}