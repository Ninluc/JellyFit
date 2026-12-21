import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/library/presentation/screens/track_list_screen.dart';
import '../features/cache/presentation/providers/cache_provider.dart';
import '../features/cache/domain/cache_sync_service.dart';
import '../features/player/presentation/screens/now_playing_screen.dart';
import '../features/player/presentation/widgets/mini_player.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/settings/presentation/providers/settings_provider.dart';
import '../l10n/app_localizations.dart';
import 'app_screen.dart';
import 'providers/app_screen_provider.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncAtStartup());
  }

  Future<void> _syncAtStartup() async {
    try {
      await ref.read(settingsProvider.future);
    } catch (_) {
      if (mounted) {
        ref.read(cacheSyncProvider.notifier).reportSettingsFailure();
      }
      return;
    }
    if (mounted) {
      await ref.read(cacheSyncProvider.notifier).synchronize();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final screen = ref.watch(appScreenProvider);
    final sync = ref.watch(cacheSyncProvider);
    final localizations = AppLocalizations.of(context)!;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final Widget page = switch (screen) {
      AppScreen.library => const TrackListScreen(),
      AppScreen.nowPlaying => const NowPlayingScreen(),
      AppScreen.settings => const SettingsScreen(),
    };

    return PopScope<Object?>(
      canPop: screen == AppScreen.nowPlaying,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && screen != AppScreen.nowPlaying) {
          ref.read(appScreenProvider.notifier).show(AppScreen.nowPlaying);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: localizations.libraryNavigation,
            onPressed: () =>
                ref.read(appScreenProvider.notifier).show(AppScreen.library),
            icon: const Icon(Icons.queue_music_rounded),
          ),
          title: const Text(
            'JellyFit',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.3),
          ),
          actions: [
            IconButton(
              key: const ValueKey('header-sync-cache'),
              tooltip: localizations.syncCache,
              onPressed: sync.status == CacheSyncStatus.running
                  ? null
                  : () => ref.read(cacheSyncProvider.notifier).synchronize(),
              icon: sync.status == CacheSyncStatus.running
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
            ),
            IconButton(
              tooltip: localizations.settingsNavigation,
              onPressed: () =>
                  ref.read(appScreenProvider.notifier).show(AppScreen.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: Column(
          children: [
            if (sync.status == CacheSyncStatus.running)
              Material(
                key: const ValueKey('sync-status-banner'),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Row(
                      children: [
                        Text(
                          '${sync.completed}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: sync.total == 0
                                ? null
                                : sync.completed / sync.total,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${sync.total}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                reverseDuration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.06),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(screen), child: page),
              ),
            ),
          ],
        ),
        bottomNavigationBar: screen == AppScreen.nowPlaying
            ? null
            : MiniPlayer(
                onOpen: () => ref
                    .read(appScreenProvider.notifier)
                    .show(AppScreen.nowPlaying),
              ),
      ),
    );
  }
}
