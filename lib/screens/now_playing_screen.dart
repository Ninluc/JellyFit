import 'package:flutter/material.dart';

import '../models/demo_track.dart';
import '../widgets/demo_notice.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({required this.onDemoControlTap, super.key});

  final VoidCallback onDemoControlTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final track = demoTracks.first;

    return LayoutBuilder(
      key: const ValueKey('now-playing-screen'),
      builder: (context, constraints) {
        final desiredArtworkSize = (constraints.maxHeight * 0.38)
            .clamp(120.0, 300.0)
            .toDouble();
        final availableArtworkWidth = constraints.maxWidth - 48;
        final artworkSize = desiredArtworkSize < availableArtworkWidth
            ? desiredArtworkSize
            : availableArtworkWidth;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 36)
                  .clamp(0.0, double.infinity)
                  .toDouble(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoNotice(
                  label: 'PREVIEW',
                  message: 'sample track · no audio playing',
                ),
                const SizedBox(height: 22),
                Center(
                  child: SizedBox(
                    width: artworkSize,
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              size: 80,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ARTWORK PREVIEW',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  track.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${track.artist} · ${track.album}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                Semantics(
                  label:
                      'Sample track progress, 1 minute 24 seconds of 3 minutes 28 seconds',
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
                      track.duration,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Demo previous track control',
                      onPressed: onDemoControlTap,
                      icon: const Icon(Icons.skip_previous_rounded),
                      iconSize: 34,
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 56,
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: IconButton.filled(
                        tooltip: 'Demo pause control',
                        onPressed: onDemoControlTap,
                        icon: const Icon(Icons.pause_rounded, size: 36),
                      ),
                    ),
                    const SizedBox(width: 14),
                    IconButton(
                      tooltip: 'Demo next track control',
                      onPressed: onDemoControlTap,
                      icon: const Icon(Icons.skip_next_rounded),
                      iconSize: 34,
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 56,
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
