import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

void main() {
  group('JellyfinSettingsValidator', () {
    test('accepts complete valid settings', () {
      const settings = JellyfinSettings(
        serverUrl: 'https://jellyfin.example.com/',
        apiKey: 'secret-api-key',
        userId: 'user-id',
        musicLibraryId: 'music-library-id',
        cacheLocation: '/tmp/jellyfit',
        maximumCachedTracks: 250,
        wifiOnlySync: true,
      );

      expect(JellyfinSettingsValidator.validate(settings), isEmpty);
      expect(
        JellyfinSettingsValidator.normalizeServerUrl(
          'https://jellyfin.example.com/',
        ),
        'https://jellyfin.example.com',
      );
    });

    test('rejects invalid or missing required values', () {
      const settings = JellyfinSettings(
        serverUrl: 'ftp://invalid.example.com',
        maximumCachedTracks: 0,
      );

      final errors = JellyfinSettingsValidator.validate(settings);

      expect(errors[SettingsField.serverUrl], 'invalidUrl');
      expect(errors[SettingsField.apiKey], 'required');
      expect(errors[SettingsField.userId], 'required');
      expect(errors[SettingsField.musicLibrary], 'required');
      expect(errors[SettingsField.cacheLocation], 'required');
      expect(errors[SettingsField.maximumCachedTracks], 'positiveInteger');
    });

    test('rejects URLs with embedded credentials', () {
      const settings = JellyfinSettings(
        serverUrl: 'https://user:password@jellyfin.example.com',
        apiKey: 'key',
        userId: 'user',
        musicLibraryId: 'library',
        cacheLocation: '/tmp/jellyfit',
        maximumCachedTracks: 1,
      );

      expect(
        JellyfinSettingsValidator.validate(settings)[SettingsField.serverUrl],
        'invalidUrl',
      );
    });

    test(
      'AudioMuse is optional but requires a complete valid configuration',
      () {
        expect(
          JellyfinSettingsValidator.validateAudioMuse(
            const AudioMuseSettings(),
          ),
          isEmpty,
        );
        expect(
          JellyfinSettingsValidator.validateAudioMuse(
            const AudioMuseSettings(
              serverUrl: 'ftp://invalid.example.com',
              username: 'user',
            ),
          ),
          {
            SettingsField.audioMuseServerUrl: 'invalidUrl',
            SettingsField.audioMusePassword: 'required',
          },
        );
        expect(
          JellyfinSettingsValidator.validateAudioMuse(
            const AudioMuseSettings(password: 'password'),
          )[SettingsField.audioMuseServerUrl],
          'required',
        );
      },
    );
  });
}
