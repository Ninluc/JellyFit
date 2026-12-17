import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Tooltip for the button that opens the track list.
  ///
  /// In en, this message translates to:
  /// **'Music library'**
  String get libraryNavigation;

  /// Tooltip for the button that opens settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsNavigation;

  /// No description provided for @yourMusic.
  ///
  /// In en, this message translates to:
  /// **'Your music'**
  String get yourMusic;

  /// Number of completed tracks currently available offline.
  ///
  /// In en, this message translates to:
  /// **'Offline cache · {count} tracks'**
  String cachedTrackCount(int count);

  /// Accessible track description.
  ///
  /// In en, this message translates to:
  /// **'{title} by {artist}, album {album}, {duration}'**
  String songAccessibilityLabel(
    Object title,
    Object artist,
    Object album,
    Object duration,
  );

  /// Accessible label for opening the current song screen.
  ///
  /// In en, this message translates to:
  /// **'Open Now Playing for {title} by {artist}'**
  String openNowPlaying(Object title, Object artist);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @previousTrack.
  ///
  /// In en, this message translates to:
  /// **'Previous track'**
  String get previousTrack;

  /// No description provided for @nextTrack.
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get nextTrack;

  /// No description provided for @albumArtwork.
  ///
  /// In en, this message translates to:
  /// **'Album artwork'**
  String get albumArtwork;

  /// No description provided for @trackProgress.
  ///
  /// In en, this message translates to:
  /// **'Track progress: {position} of {duration}'**
  String trackProgress(Object position, Object duration);

  /// No description provided for @jellyfin.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin'**
  String get jellyfin;

  /// No description provided for @jellyfinServer.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin server'**
  String get jellyfinServer;

  /// No description provided for @serverUrlGuidance.
  ///
  /// In en, this message translates to:
  /// **'Enter the full address, including http:// or https://.'**
  String get serverUrlGuidance;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKey;

  /// No description provided for @apiKeyGuidance.
  ///
  /// In en, this message translates to:
  /// **'Find or create an API key in Jellyfin Dashboard → API Keys.'**
  String get apiKeyGuidance;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @userIdGuidance.
  ///
  /// In en, this message translates to:
  /// **'In Jellyfin Dashboard → Users, select your account and copy its user ID.'**
  String get userIdGuidance;

  /// No description provided for @musicLibrary.
  ///
  /// In en, this message translates to:
  /// **'Music library'**
  String get musicLibrary;

  /// No description provided for @musicLibraryGuidance.
  ///
  /// In en, this message translates to:
  /// **'Select the music library on your Jellyfin server.'**
  String get musicLibraryGuidance;

  /// No description provided for @offlineCache.
  ///
  /// In en, this message translates to:
  /// **'Offline cache'**
  String get offlineCache;

  /// No description provided for @cacheLocation.
  ///
  /// In en, this message translates to:
  /// **'Cache location'**
  String get cacheLocation;

  /// No description provided for @cacheLocationGuidance.
  ///
  /// In en, this message translates to:
  /// **'Choose where downloaded music will be stored.'**
  String get cacheLocationGuidance;

  /// No description provided for @wifiOnlySync.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only sync'**
  String get wifiOnlySync;

  /// No description provided for @wifiOnlySyncGuidance.
  ///
  /// In en, this message translates to:
  /// **'Avoid downloading music over a mobile connection.'**
  String get wifiOnlySyncGuidance;

  /// No description provided for @syncCache.
  ///
  /// In en, this message translates to:
  /// **'Sync cache'**
  String get syncCache;

  /// No description provided for @loadingCachedTracks.
  ///
  /// In en, this message translates to:
  /// **'Loading offline tracks…'**
  String get loadingCachedTracks;

  /// No description provided for @cacheLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load cached tracks.'**
  String get cacheLoadFailed;

  /// No description provided for @noCachedTracks.
  ///
  /// In en, this message translates to:
  /// **'No tracks are cached yet. Sync while online to listen offline.'**
  String get noCachedTracks;

  /// No description provided for @noCachedTracksInLibrary.
  ///
  /// In en, this message translates to:
  /// **'No tracks are cached yet. Sync with Jellyfin to download music from the {libraryName} library.'**
  String noCachedTracksInLibrary(String libraryName);

  /// No description provided for @searchTracks.
  ///
  /// In en, this message translates to:
  /// **'Search tracks'**
  String get searchTracks;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching tracks.'**
  String get noSearchResults;

  /// No description provided for @syncProgress.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing tracks: {completed} of {total}'**
  String syncProgress(int completed, int total);

  /// No description provided for @syncDeferredOffline.
  ///
  /// In en, this message translates to:
  /// **'Sync deferred. Connect to the internet to download tracks.'**
  String get syncDeferredOffline;

  /// No description provided for @syncDeferredWifi.
  ///
  /// In en, this message translates to:
  /// **'Sync deferred. Connect to Wi-Fi to download tracks.'**
  String get syncDeferredWifi;

  /// No description provided for @syncNeedsConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Configure and save Jellyfin settings before syncing.'**
  String get syncNeedsConfiguration;

  /// No description provided for @syncFinished.
  ///
  /// In en, this message translates to:
  /// **'Offline cache is up to date.'**
  String get syncFinished;

  /// No description provided for @syncPartial.
  ///
  /// In en, this message translates to:
  /// **'Sync finished with some errors. Completed tracks remain available offline.'**
  String get syncPartial;

  /// No description provided for @syncDownloadIssues.
  ///
  /// In en, this message translates to:
  /// **'Some tracks could not be downloaded. Check your server or connection and retry; completed tracks are kept.'**
  String get syncDownloadIssues;

  /// No description provided for @syncStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'The selected cache folder is unavailable or not writable. Choose a folder again in Settings; cached tracks are kept.'**
  String get syncStorageFailed;

  /// No description provided for @syncSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your Jellyfin settings. Open Settings and try again.'**
  String get syncSettingsFailed;

  /// No description provided for @syncServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the music library from Jellyfin. Check the server connection and retry.'**
  String get syncServerFailed;

  /// No description provided for @syncNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the network connection. Retry synchronization.'**
  String get syncNetworkFailed;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not synchronize the offline cache. Cached tracks are still available.'**
  String get syncFailed;

  /// No description provided for @cachedPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play this cached track. Check the cache folder and sync again if needed.'**
  String get cachedPlaybackFailed;

  /// No description provided for @cacheFolderPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the folder picker. Check device storage access and try again.'**
  String get cacheFolderPickerFailed;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get saveSettings;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Jellyfin connection'**
  String get testConnection;

  /// No description provided for @chooseCacheLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose cache location'**
  String get chooseCacheLocation;

  /// No description provided for @requiredSetting.
  ///
  /// In en, this message translates to:
  /// **'This setting is required.'**
  String get requiredSetting;

  /// No description provided for @invalidServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTP or HTTPS server URL.'**
  String get invalidServerUrl;

  /// No description provided for @positiveTrackCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole number.'**
  String get positiveTrackCount;

  /// No description provided for @invalidSettings.
  ///
  /// In en, this message translates to:
  /// **'Review the highlighted settings.'**
  String get invalidSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings.'**
  String get settingsSaveFailed;

  /// No description provided for @settingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings.'**
  String get settingsLoadFailed;

  /// No description provided for @connectionSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Jellyfin connection successful.'**
  String get connectionSuccessful;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to Jellyfin.'**
  String get connectionFailed;

  /// No description provided for @audioMuse.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse-AI (optional BPM fallback)'**
  String get audioMuse;

  /// No description provided for @audioMuseServer.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse server'**
  String get audioMuseServer;

  /// No description provided for @audioMuseServerGuidance.
  ///
  /// In en, this message translates to:
  /// **'Enter the base address of your AudioMuse-AI server.'**
  String get audioMuseServerGuidance;

  /// No description provided for @audioMuseUsername.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse username'**
  String get audioMuseUsername;

  /// No description provided for @audioMusePassword.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse password'**
  String get audioMusePassword;

  /// No description provided for @audioMuseCredentialsGuidance.
  ///
  /// In en, this message translates to:
  /// **'Optional when your AudioMuse server does not require sign-in. Credentials are stored securely.'**
  String get audioMuseCredentialsGuidance;

  /// No description provided for @testAudioMuseConnection.
  ///
  /// In en, this message translates to:
  /// **'Test AudioMuse connection'**
  String get testAudioMuseConnection;

  /// No description provided for @audioMuseConnectionSuccessful.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse connection successful.'**
  String get audioMuseConnectionSuccessful;

  /// No description provided for @audioMuseConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to AudioMuse. Check the server and sign-in details.'**
  String get audioMuseConnectionFailed;

  /// No description provided for @syncAudioMuseFailed.
  ///
  /// In en, this message translates to:
  /// **'AudioMuse BPM metadata was unavailable. Jellyfin tracks still synced; tracks without Jellyfin BPM may remain unmatched.'**
  String get syncAudioMuseFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
