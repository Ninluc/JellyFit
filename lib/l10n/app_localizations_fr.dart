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
  String sampleLibraryCount(int count) {
    return 'Bibliothèque d’exemple · $count titres';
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
  String get maximumCachedTracks => 'Nombre maximum de titres en cache';

  @override
  String get maximumCachedTracksGuidance =>
      'Définissez le nombre maximal de titres conservés sur cet appareil.';

  @override
  String get wifiOnlySync => 'Synchronisation en Wi-Fi uniquement';

  @override
  String get wifiOnlySyncGuidance =>
      'Évitez de télécharger de la musique via le réseau mobile.';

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
}
