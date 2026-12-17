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
  String cachedTrackCount(int count) {
    return 'Offline cache · $count tracks';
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
  String get wifiOnlySync => 'Wi-Fi only sync';

  @override
  String get wifiOnlySyncGuidance =>
      'Avoid downloading music over a mobile connection.';

  @override
  String get syncCache => 'Sync cache';

  @override
  String get loadingCachedTracks => 'Loading offline tracks…';

  @override
  String get cacheLoadFailed => 'Could not load cached tracks.';

  @override
  String get noCachedTracks =>
      'No tracks are cached yet. Sync while online to listen offline.';

  @override
  String noCachedTracksInLibrary(String libraryName) {
    return 'No tracks are cached yet. Sync with Jellyfin to download music from the $libraryName library.';
  }

  @override
  String get searchTracks => 'Search tracks';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No matching tracks.';

  @override
  String syncProgress(int completed, int total) {
    return 'Synchronizing tracks: $completed of $total';
  }

  @override
  String get syncDeferredOffline =>
      'Sync deferred. Connect to the internet to download tracks.';

  @override
  String get syncDeferredWifi =>
      'Sync deferred. Connect to Wi-Fi to download tracks.';

  @override
  String get syncNeedsConfiguration =>
      'Configure and save Jellyfin settings before syncing.';

  @override
  String get syncFinished => 'Offline cache is up to date.';

  @override
  String get syncPartial =>
      'Sync finished with some errors. Completed tracks remain available offline.';

  @override
  String get syncDownloadIssues =>
      'Some tracks could not be downloaded. Check your server or connection and retry; completed tracks are kept.';

  @override
  String get syncStorageFailed =>
      'The selected cache folder is unavailable or not writable. Choose a folder again in Settings; cached tracks are kept.';

  @override
  String get syncSettingsFailed =>
      'Could not load your Jellyfin settings. Open Settings and try again.';

  @override
  String get syncServerFailed =>
      'Could not read the music library from Jellyfin. Check the server connection and retry.';

  @override
  String get syncNetworkFailed =>
      'Could not check the network connection. Retry synchronization.';

  @override
  String get syncFailed =>
      'Could not synchronize the offline cache. Cached tracks are still available.';

  @override
  String get cachedPlaybackFailed =>
      'Could not play this cached track. Check the cache folder and sync again if needed.';

  @override
  String get cacheFolderPickerFailed =>
      'Could not open the folder picker. Check device storage access and try again.';

  @override
  String get play => 'Play';

  @override
  String get saveSettings => 'Save settings';

  @override
  String get testConnection => 'Test Jellyfin connection';

  @override
  String get chooseCacheLocation => 'Choose cache location';

  @override
  String get requiredSetting => 'This setting is required.';

  @override
  String get invalidServerUrl => 'Enter a valid HTTP or HTTPS server URL.';

  @override
  String get positiveTrackCount => 'Enter a positive whole number.';

  @override
  String get invalidSettings => 'Review the highlighted settings.';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsSaveFailed => 'Could not save settings.';

  @override
  String get settingsLoadFailed => 'Could not load settings.';

  @override
  String get connectionSuccessful => 'Jellyfin connection successful.';

  @override
  String get connectionFailed => 'Could not connect to Jellyfin.';

  @override
  String get audioMuse => 'AudioMuse-AI (optional BPM fallback)';

  @override
  String get audioMuseServer => 'AudioMuse server';

  @override
  String get audioMuseServerGuidance =>
      'Enter the base address of your AudioMuse-AI server.';

  @override
  String get audioMuseUsername => 'AudioMuse username';

  @override
  String get audioMusePassword => 'AudioMuse password';

  @override
  String get audioMuseCredentialsGuidance =>
      'Optional when your AudioMuse server does not require sign-in. Credentials are stored securely.';

  @override
  String get testAudioMuseConnection => 'Test AudioMuse connection';

  @override
  String get audioMuseConnectionSuccessful =>
      'AudioMuse connection successful.';

  @override
  String get audioMuseConnectionFailed =>
      'Could not connect to AudioMuse. Check the server and sign-in details.';

  @override
  String get syncAudioMuseFailed =>
      'AudioMuse BPM metadata was unavailable. Jellyfin tracks still synced; tracks without Jellyfin BPM may remain unmatched.';
}
