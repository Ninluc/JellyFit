// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get libraryNavigation => 'Bibliothèque musicale';

  @override
  String get settingsNavigation => 'Paramètres';

  @override
  String get yourMusic => 'Votre musique';

  @override
  String cachedTrackCount(int count) {
    return 'Cache hors ligne · $count titres';
  }

  @override
  String songAccessibilityLabel(
    Object title,
    Object artist,
    Object album,
    Object duration,
  ) {
    return '$title par $artist, album $album, $duration';
  }

  @override
  String openNowPlaying(Object title, Object artist) {
    return 'Ouvrir le lecteur pour $title par $artist';
  }

  @override
  String get pause => 'Mettre en pause';

  @override
  String get previousTrack => 'Titre précédent';

  @override
  String get nextTrack => 'Titre suivant';

  @override
  String get albumArtwork => 'Pochette de l’album';

  @override
  String trackProgress(Object position, Object duration) {
    return 'Progression du titre : $position sur $duration';
  }

  @override
  String get jellyfin => 'Jellyfin';

  @override
  String get jellyfinServer => 'Serveur Jellyfin';

  @override
  String get serverUrlGuidance =>
      'Saisissez l’adresse complète, avec http:// ou https://.';

  @override
  String get apiKey => 'Clé API';

  @override
  String get apiKeyGuidance =>
      'Trouvez ou créez une clé API dans Tableau de bord Jellyfin → Clés API.';

  @override
  String get userId => 'Identifiant utilisateur';

  @override
  String get userIdGuidance =>
      'Dans Tableau de bord Jellyfin → Utilisateurs, sélectionnez votre compte et copiez son identifiant.';

  @override
  String get musicLibrary => 'Bibliothèque musicale';

  @override
  String get musicLibraryGuidance =>
      'Sélectionnez la bibliothèque musicale de votre serveur Jellyfin.';

  @override
  String get offlineCache => 'Cache hors ligne';

  @override
  String get cacheLocation => 'Emplacement du cache';

  @override
  String get cacheLocationGuidance =>
      'Choisissez où la musique téléchargée sera stockée.';

  @override
  String get wifiOnlySync => 'Synchronisation en Wi-Fi uniquement';

  @override
  String get wifiOnlySyncGuidance =>
      'Évitez de télécharger de la musique via le réseau mobile.';

  @override
  String get syncCache => 'Synchroniser le cache';

  @override
  String get loadingCachedTracks => 'Chargement des titres hors ligne…';

  @override
  String get cacheLoadFailed => 'Impossible de charger les titres en cache.';

  @override
  String get noCachedTracks =>
      'Aucun titre n’est encore en cache. Synchronisez-vous en ligne pour écouter hors ligne.';

  @override
  String noCachedTracksInLibrary(String libraryName) {
    return 'Aucun titre n’est encore en cache. Synchronisez avec Jellyfin pour télécharger la musique de la bibliothèque $libraryName.';
  }

  @override
  String get searchTracks => 'Rechercher des titres';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get noSearchResults => 'Aucun titre correspondant.';

  @override
  String syncProgress(int completed, int total) {
    return 'Synchronisation des titres : $completed sur $total';
  }

  @override
  String get syncDeferredOffline =>
      'Synchronisation reportée. Connectez-vous à Internet pour télécharger des titres.';

  @override
  String get syncDeferredWifi =>
      'Synchronisation reportée. Connectez-vous au Wi-Fi pour télécharger des titres.';

  @override
  String get syncNeedsConfiguration =>
      'Configurez et enregistrez Jellyfin avant la synchronisation.';

  @override
  String get syncFinished => 'Le cache hors ligne est à jour.';

  @override
  String get syncPartial =>
      'Synchronisation terminée avec des erreurs. Les titres téléchargés restent disponibles hors ligne.';

  @override
  String get syncDownloadIssues =>
      'Certains titres n’ont pas pu être téléchargés. Vérifiez le serveur ou la connexion, puis réessayez ; les titres terminés sont conservés.';

  @override
  String get syncStorageFailed =>
      'L’emplacement du cache est indisponible ou en lecture seule. Choisissez à nouveau un dossier dans les paramètres ; les titres en cache sont conservés.';

  @override
  String get syncSettingsFailed =>
      'Impossible de charger les paramètres Jellyfin. Ouvrez les paramètres et réessayez.';

  @override
  String get syncServerFailed =>
      'Impossible de lire la bibliothèque musicale depuis Jellyfin. Vérifiez la connexion au serveur, puis réessayez.';

  @override
  String get syncNetworkFailed =>
      'Impossible de vérifier la connexion réseau. Réessayez la synchronisation.';

  @override
  String get syncFailed =>
      'Impossible de synchroniser le cache hors ligne. Les titres en cache restent disponibles.';

  @override
  String get cachedPlaybackFailed =>
      'Impossible de lire ce titre en cache. Vérifiez le dossier du cache et relancez la synchronisation si nécessaire.';

  @override
  String get cacheFolderPickerFailed =>
      'Impossible d’ouvrir le sélecteur de dossier. Vérifiez l’accès au stockage de l’appareil, puis réessayez.';

  @override
  String get play => 'Lire';

  @override
  String get saveSettings => 'Enregistrer les paramètres';

  @override
  String get testConnection => 'Tester la connexion à Jellyfin';

  @override
  String get chooseCacheLocation => 'Choisir l’emplacement du cache';

  @override
  String get requiredSetting => 'Ce paramètre est obligatoire.';

  @override
  String get invalidServerUrl =>
      'Saisissez une URL de serveur HTTP ou HTTPS valide.';

  @override
  String get positiveTrackCount => 'Saisissez un nombre entier positif.';

  @override
  String get invalidSettings => 'Vérifiez les paramètres signalés.';

  @override
  String get settingsSaved => 'Paramètres enregistrés.';

  @override
  String get settingsSaveFailed => 'Impossible d’enregistrer les paramètres.';

  @override
  String get settingsLoadFailed => 'Impossible de charger les paramètres.';

  @override
  String get connectionSuccessful => 'Connexion à Jellyfin réussie.';

  @override
  String get connectionFailed => 'Impossible de se connecter à Jellyfin.';

  @override
  String get audioMuse => 'AudioMuse-AI (solution BPM facultative)';

  @override
  String get audioMuseServer => 'Serveur AudioMuse';

  @override
  String get audioMuseServerGuidance =>
      'Saisissez l’adresse de base de votre serveur AudioMuse-AI.';

  @override
  String get audioMuseUsername => 'Nom d’utilisateur AudioMuse';

  @override
  String get audioMusePassword => 'Mot de passe AudioMuse';

  @override
  String get audioMuseCredentialsGuidance =>
      'Facultatif si votre serveur AudioMuse ne demande pas de connexion. Les identifiants sont stockés de manière sécurisée.';

  @override
  String get testAudioMuseConnection => 'Tester la connexion à AudioMuse';

  @override
  String get audioMuseConnectionSuccessful => 'Connexion à AudioMuse réussie.';

  @override
  String get audioMuseConnectionFailed =>
      'Impossible de se connecter à AudioMuse. Vérifiez le serveur et les identifiants.';

  @override
  String get syncAudioMuseFailed =>
      'Les BPM AudioMuse sont indisponibles. Les titres Jellyfin ont été synchronisés ; certains titres sans BPM Jellyfin peuvent rester sans correspondance.';
}
