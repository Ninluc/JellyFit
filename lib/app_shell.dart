import 'package:flutter/material.dart';

import 'screens/now_playing_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/track_list_screen.dart';
import 'widgets/demo_mini_player.dart';

enum _AppScreen { trackList, nowPlaying, settings }

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  _AppScreen _screen = _AppScreen.trackList;

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openNowPlaying() {
    setState(() => _screen = _AppScreen.nowPlaying);
  }

  Widget _buildScreen() {
    return switch (_screen) {
      _AppScreen.trackList => TrackListScreen(
        onTrackTap: (_) => _openNowPlaying(),
      ),
      _AppScreen.nowPlaying => NowPlayingScreen(
        onDemoControlTap: () => _showDemoMessage(
          'Demo control only — audio playback is not connected.',
        ),
      ),
      _AppScreen.settings => SettingsScreen(
        onDemoControlTap: () => _showDemoMessage(
          'Example settings only — nothing is saved or connected.',
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isNowPlaying = _screen == _AppScreen.nowPlaying;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Track list',
          onPressed: () => setState(() => _screen = _AppScreen.trackList),
          icon: const Icon(Icons.queue_music_rounded),
        ),
        title: const Text(
          'JellyFit',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.3),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => setState(() => _screen = _AppScreen.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        reverseDuration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_screen), child: _buildScreen()),
      ),
      bottomNavigationBar: isNowPlaying
          ? null
          : DemoMiniPlayer(
              onOpen: _openNowPlaying,
              onPauseTap: () => _showDemoMessage(
                'Demo control only — audio playback is not connected.',
              ),
            ),
    );
  }
}
