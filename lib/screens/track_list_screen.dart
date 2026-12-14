import 'package:flutter/material.dart';

import '../models/demo_track.dart';
import '../widgets/demo_notice.dart';

class TrackListScreen extends StatelessWidget {
  const TrackListScreen({required this.onTrackTap, super.key});

  final ValueChanged<DemoTrack> onTrackTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      key: const ValueKey('track-list-screen'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const DemoNotice(),
        const SizedBox(height: 22),
        Text(
          'Your music',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          '${demoTracks.length} example tracks',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        for (final (index, track) in demoTracks.indexed) ...[
          Card(
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              label:
                  'Preview sample track ${track.title} by ${track.artist}, '
                  'album ${track.album}, ${track.duration}',
              child: InkWell(
                onTap: () => onTrackTap(track),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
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
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${track.artist} · ${track.album}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        track.duration,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
