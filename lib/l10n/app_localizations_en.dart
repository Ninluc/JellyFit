// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get libraryNavigation => 'Music library';

  @override
  String get settingsNavigation => 'Settings';

  @override
  String get yourMusic => 'Your music';

  @override
  String sampleLibraryCount(int count) {
    return 'Sample library · $count tracks';
  }

  @override
  String songAccessibilityLabel(
    Object title,
    Object artist,
    Object album,
    Object duration,
  ) {
    return '$title by $artist, album $album, $duration';
  }

  @override
  String openNowPlaying(Object title, Object artist) {
    return 'Open Now Playing for $title by $artist';
  }

  @override
  String get pause => 'Pause';

  @override
  String get previousTrack => 'Previous track';

  @override
  String get nextTrack => 'Next track';

  @override
  String get albumArtwork => 'Album artwork';

  @override
  String trackProgress(Object position, Object duration) {
    return 'Track progress: $position of $duration';
  }

  @override
  String get jellyfin => 'Jellyfin';

  @override
  String get jellyfinServer => 'Jellyfin server';

  @override
  String get serverUrlGuidance =>
      'Enter the full address, including http:// or https://.';

  @override
  String get apiKey => 'API key';

  @override
  String get apiKeyGuidance =>
      'Find or create an API key in Jellyfin Dashboard → API Keys.';

  @override
  String get userId => 'User ID';

  @override
  String get userIdGuidance =>
      'In Jellyfin Dashboard → Users, select your account and copy its user ID.';

  @override
  String get musicLibrary => 'Music library';

  @override
  String get musicLibraryGuidance =>
      'Select the music library on your Jellyfin server.';

  @override
  String get offlineCache => 'Offline cache';

  @override
  String get cacheLocation => 'Cache location';

  @override
  String get cacheLocationGuidance =>
      'Choose where downloaded music will be stored.';

  @override
  String get maximumCachedTracks => 'Maximum cached tracks';

  @override
  String get maximumCachedTracksGuidance =>
      'Set the maximum number of tracks to keep on this device.';

  @override
  String get wifiOnlySync => 'Wi-Fi only sync';

  @override
  String get wifiOnlySyncGuidance =>
      'Avoid downloading music over a mobile connection.';
}
