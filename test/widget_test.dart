import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/app/jellyfit_app.dart';
import 'package:jellyfit/core/domain/models/song.dart';
import 'package:jellyfit/features/cache/domain/cache_repository.dart';
import 'package:jellyfit/features/cache/domain/cache_sync_service.dart';
import 'package:jellyfit/features/cache/presentation/providers/cache_provider.dart';
import 'package:jellyfit/features/library/data/sample_songs.dart';
import 'package:jellyfit/features/player/data/offline_audio_player.dart';
import 'package:jellyfit/features/player/presentation/providers/offline_audio_player_provider.dart';
import 'package:jellyfit/features/settings/data/audiomuse_settings_client.dart';
import 'package:jellyfit/features/settings/data/jellyfin_settings_client.dart';
import 'package:jellyfit/features/settings/data/settings_repository.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';
import 'package:jellyfit/features/settings/presentation/providers/settings_provider.dart';

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _buildApp({
  Locale? locale,
  List<Song> songs = sampleSongs,
  _TestCacheSynchronizer? synchronizer,
  _TestOfflineAudioPlayer? offlinePlayer,
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(_TestSettingsRepository()),
      appSupportDirectoryProvider.overrideWithValue(
        () async => Directory.systemTemp,
      ),
      jellyfinSettingsClientProvider.overrideWithValue(
        _RecordingJellyfinClient(),
      ),
      ..._cacheTestOverrides(
        songs: songs,
        synchronizer: synchronizer,
        offlinePlayer: offlinePlayer,
      ),
    ],
    child: JellyFitApp(locale: locale),
  );
}

List<Override> _cacheTestOverrides({
  List<Song> songs = sampleSongs,
  _TestCacheSynchronizer? synchronizer,
  _TestOfflineAudioPlayer? offlinePlayer,
}) {
  return [
    cacheRepositoryProvider.overrideWithValue(_TestCacheRepository(songs)),
    cacheSyncServiceProvider.overrideWithValue(
      synchronizer ?? _TestCacheSynchronizer(),
    ),
    offlineAudioPlayerProvider.overrideWithValue(
      offlinePlayer ?? _TestOfflineAudioPlayer(),
    ),
  ];
}

void main() {
  testWidgets('starts on the sample library with movement-friendly controls', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Your music'), findsOneWidget);
    expect(find.text('Offline cache · 4 tracks'), findsOneWidget);
    expect(find.text('Highway to Hell'), findsWidgets);

    final pauseButton = tester.getSize(
      find.byKey(const ValueKey('mini-player-pause')),
    );
    expect(pauseButton.width, greaterThanOrEqualTo(88));
    expect(pauseButton.height, greaterThanOrEqualTo(88));

    await tester.tap(find.byKey(const ValueKey('mini-player-pause')));
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('empty offline cache exposes localized sync feedback', (
    tester,
  ) async {
    useMobileViewport(tester);
    final synchronizer = _TestCacheSynchronizer();
    await tester.pumpWidget(
      _buildApp(songs: const [], synchronizer: synchronizer),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No tracks are cached yet. Sync with Jellyfin to download music from the  library.',
      ),
      findsOneWidget,
    );
    final callsBeforeTap = synchronizer.calls;
    await tester.tap(find.byKey(const ValueKey('sync-cache')));
    await tester.pumpAndSettle();

    expect(synchronizer.calls, callsBeforeTap + 1);
  });

  testWidgets('selecting a cached track starts local playback', (tester) async {
    useMobileViewport(tester);
    const song = Song(
      itemId: 'offline-1',
      title: 'Cached Song',
      artist: 'Artist',
      album: 'Album',
      duration: '3:00',
      localAudioUri: 'file:///cache/offline-1.mp3',
    );
    final player = _TestOfflineAudioPlayer();
    await tester.pumpWidget(
      _buildApp(songs: const [song], offlinePlayer: player),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('song-Cached Song')));
    await tester.pumpAndSettle();

    expect(player.playedSongs, [song]);
    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
  });

  testWidgets('settings wait for preferences instead of timing out', (
    tester,
  ) async {
    useMobileViewport(tester);
    final repository = _DelayedSettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          appSupportDirectoryProvider.overrideWithValue(
            () async => Directory.systemTemp,
          ),
          ..._cacheTestOverrides(),
        ],
        child: const JellyFitApp(),
      ),
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.complete(
      const JellyfinSettings(
        serverUrl: 'https://music.example.com',
        cacheLocation: '/persisted/cache',
      ),
    );
    await tester.pumpAndSettle();

    final cacheLocation = find.byKey(const ValueKey('cache-location'));
    await tester.scrollUntilVisible(
      cacheLocation,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final cacheField = tester.widget<TextField>(cacheLocation);
    expect(cacheField.controller?.text, '/persisted/cache');
  });

  testWidgets('opening settings can test saved Jellyfin credentials', (
    tester,
  ) async {
    useMobileViewport(tester);
    final client = _RecordingJellyfinClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            _TestSettingsRepository(
              settings: const JellyfinSettings(
                serverUrl: 'https://jellyfin.example.com',
                apiKey: 'secret',
                userId: 'user-id',
                musicLibraryId: 'music',
                musicLibraryName: 'Music',
                cacheLocation: '/cache',
              ),
            ),
          ),
          appSupportDirectoryProvider.overrideWithValue(
            () async => Directory.systemTemp,
          ),
          jellyfinSettingsClientProvider.overrideWithValue(client),
          ..._cacheTestOverrides(),
        ],
        child: const JellyFitApp(),
      ),
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(client.libraryRequestCount, 0);
    expect(find.text('Could not connect to Jellyfin.'), findsNothing);
  });

  testWidgets('AudioMuse settings connection button tests the entered server', (
    tester,
  ) async {
    useMobileViewport(tester);
    final client = _RecordingAudioMuseClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            _TestSettingsRepository(),
          ),
          appSupportDirectoryProvider.overrideWithValue(
            () async => Directory.systemTemp,
          ),
          audioMuseSettingsClientProvider.overrideWithValue(client),
          ..._cacheTestOverrides(),
        ],
        child: const JellyFitApp(),
      ),
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    final serverField = find.byKey(const ValueKey('audiomuse-server-url'));
    await tester.scrollUntilVisible(
      serverField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(serverField, 'https://audiomuse.example.com');
    final testButton = find.byKey(const ValueKey('test-audiomuse-connection'));
    await tester.scrollUntilVisible(
      testButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(testButton);
    await tester.pumpAndSettle();

    expect(client.testedSettings?.serverUrl, 'https://audiomuse.example.com');
    expect(find.text('AudioMuse connection successful.'), findsOneWidget);
  });

  testWidgets('settings save button has a larger vertical target', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    final saveButton = find.byKey(const ValueKey('save-settings'));
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(saveButton, findsOneWidget);
    expect(tester.getSize(saveButton).height, greaterThanOrEqualTo(60));
  });

  testWidgets('header navigates between library and settings', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Jellyfin'), findsOneWidget);
    expect(
      find.text('Enter the full address, including http:// or https://.'),
      findsOneWidget,
    );
    expect(
      find.text('Find or create an API key in Jellyfin Dashboard → API Keys.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'In Jellyfin Dashboard → Users, select your account and copy its user ID.',
      ),
      findsOneWidget,
    );
    final audioMusePasswordFinder = find.byKey(
      const ValueKey('audiomuse-password'),
    );
    await tester.scrollUntilVisible(
      audioMusePasswordFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AudioMuse-AI (optional BPM fallback)'), findsOneWidget);
    final audioMusePassword = tester.widget<TextField>(audioMusePasswordFinder);
    expect(audioMusePassword.obscureText, isTrue);

    await tester.tap(find.byTooltip('Music library'));
    await tester.pumpAndSettle();

    expect(find.text('Your music'), findsOneWidget);
  });

  testWidgets('system back from the library opens now playing', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
  });

  testWidgets('system back from settings opens now playing', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
  });

  testWidgets('system back is allowed to exit from now playing', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());
    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    final popScope = tester.widget<PopScope<Object?>>(
      find.byType(PopScope<Object?>),
    );
    expect(popScope.canPop, isTrue);
  });

  testWidgets('mini-player and song rows open the now-playing screen', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp());

    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
    expect(find.text('Highway to Hell'), findsOneWidget);
    expect(find.byTooltip('Play'), findsOneWidget);
    expect(find.byTooltip('Previous track'), findsOneWidget);
    expect(find.byTooltip('Next track'), findsOneWidget);

    await tester.tap(find.byTooltip('Music library'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('song-Back In Black')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
    expect(find.text('Back In Black'), findsOneWidget);
  });

  testWidgets('settings labels and key guidance are localized in French', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(_buildApp(locale: const Locale('fr')));
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Serveur Jellyfin'), findsWidgets);
    expect(
      find.text('Saisissez l’adresse complète, avec http:// ou https://.'),
      findsOneWidget,
    );
    expect(find.textContaining('Tableau de bord Jellyfin'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('audiomuse-server-url')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('AudioMuse-AI (solution BPM facultative)'),
      findsOneWidget,
    );
  });
}

class _TestSettingsRepository implements SettingsStore {
  _TestSettingsRepository({this.settings = const JellyfinSettings()});

  final JellyfinSettings settings;

  @override
  Future<JellyfinSettings> load() async => settings;

  @override
  Future<void> save(JellyfinSettings settings) async {}
}

class _DelayedSettingsRepository implements SettingsStore {
  final _settings = Completer<JellyfinSettings>();

  void complete(JellyfinSettings settings) => _settings.complete(settings);

  @override
  Future<JellyfinSettings> load() => _settings.future;

  @override
  Future<void> save(JellyfinSettings settings) async {}
}

class _RecordingJellyfinClient extends JellyfinSettingsClient {
  _RecordingJellyfinClient() : super(dio: Dio());

  int libraryRequestCount = 0;

  @override
  Future<List<JellyfinMusicLibrary>> getMusicLibraries(
    JellyfinSettings settings,
  ) async {
    libraryRequestCount++;
    return const [];
  }
}

class _RecordingAudioMuseClient extends AudioMuseSettingsClient {
  _RecordingAudioMuseClient() : super(dio: Dio());

  AudioMuseSettings? testedSettings;

  @override
  Future<void> testConnection(AudioMuseSettings settings) async {
    testedSettings = settings;
  }
}

class _TestCacheRepository implements CacheRepository {
  _TestCacheRepository(this.songs);

  final List<Song> songs;

  @override
  Stream<List<Song>> watchCachedSongs() => Stream.value(songs);

  @override
  Future<Set<String>> cachedItemIds() async =>
      songs.map((song) => song.itemId).toSet();

  @override
  Future<void> saveCompletedSong({
    required Song song,
    required String libraryId,
    required DateTime downloadedAt,
  }) async {}

  @override
  Future<List<CachedSongRecord>> cachedSongsOldestFirst() async => [];

  @override
  Future<void> removeCachedSong(String itemId) async {}
}

class _TestCacheSynchronizer implements CacheSynchronizer {
  int calls = 0;

  @override
  Future<CacheSyncResult> synchronize({
    required JellyfinSettings settings,
    required void Function(int completed, int total) onProgress,
  }) async {
    calls++;
    return const CacheSyncResult(
      status: CacheSyncStatus.succeeded,
      completed: 0,
      total: 0,
    );
  }
}

class _TestOfflineAudioPlayer implements OfflineAudioPlayer {
  final List<Song> playedSongs = [];

  @override
  Stream<bool> get playingStream => Stream.value(false);

  @override
  Stream<Object> get errorStream => const Stream.empty();

  @override
  Future<void> play(Song song) async {
    playedSongs.add(song);
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> dispose() async {}
}
