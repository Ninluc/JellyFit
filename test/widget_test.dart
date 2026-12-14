import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/app/jellyfit_app.dart';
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

Widget buildApp({Locale? locale}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(_TestSettingsRepository()),
      appSupportDirectoryProvider.overrideWithValue(
        () async => Directory.systemTemp,
      ),
      jellyfinSettingsClientProvider.overrideWithValue(
        _RecordingJellyfinClient(),
      ),
    ],
    child: JellyFitApp(locale: locale),
  );
}

void main() {
  testWidgets('starts on the sample library with movement-friendly controls', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

    expect(find.text('Your music'), findsOneWidget);
    expect(find.text('Sample library · 4 tracks'), findsOneWidget);
    expect(find.text('Highway to Hell'), findsWidgets);

    final pauseButton = tester.getSize(
      find.byKey(const ValueKey('mini-player-pause')),
    );
    expect(pauseButton.width, greaterThanOrEqualTo(88));
    expect(pauseButton.height, greaterThanOrEqualTo(88));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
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

    final cacheField = tester.widget<TextField>(
      find.byKey(const ValueKey('cache-location')),
    );
    expect(cacheField.controller?.text, '/persisted/cache');
  });

  testWidgets('opening settings does not connect to Jellyfin', (tester) async {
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
        ],
        child: const JellyFitApp(),
      ),
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(client.libraryRequestCount, 0);
    expect(find.text('Could not connect to Jellyfin.'), findsNothing);
  });

  testWidgets('settings save button has a larger vertical target', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    final saveButton = find.byKey(const ValueKey('save-settings'));
    await tester.drag(
      find.byKey(const ValueKey('settings-screen')),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(saveButton, findsOneWidget);
    expect(tester.getSize(saveButton).height, greaterThanOrEqualTo(60));
  });

  testWidgets('header navigates between library and settings', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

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

    await tester.tap(find.byTooltip('Music library'));
    await tester.pumpAndSettle();

    expect(find.text('Your music'), findsOneWidget);
  });

  testWidgets('mini-player and song rows open the now-playing screen', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
    expect(find.text('Highway to Hell'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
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
    await tester.pumpWidget(buildApp(locale: const Locale('fr')));
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Serveur Jellyfin'), findsWidgets);
    expect(
      find.text('Saisissez l’adresse complète, avec http:// ou https://.'),
      findsOneWidget,
    );
    expect(find.textContaining('Tableau de bord Jellyfin'), findsWidgets);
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
