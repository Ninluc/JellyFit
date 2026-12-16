enum SettingsField {
  serverUrl,
  apiKey,
  userId,
  musicLibrary,
  cacheLocation,
  maximumCachedTracks,
  audioMuseServerUrl,
  audioMuseUsername,
  audioMusePassword,
}

class AudioMuseSettings {
  const AudioMuseSettings({
    this.serverUrl = '',
    this.username = '',
    this.password = '',
  });

  final String serverUrl;
  final String username;
  final String password;
}

class JellyfinMusicLibrary {
  const JellyfinMusicLibrary({required this.id, required this.name});

  final String id;
  final String name;
}

class JellyfinSettings {
  const JellyfinSettings({
    this.serverUrl = '',
    this.apiKey = '',
    this.userId = '',
    this.musicLibraryId = '',
    this.musicLibraryName = '',
    this.cacheLocation = '',
    this.maximumCachedTracks = 500,
    this.wifiOnlySync = true,
    this.audioMuse = const AudioMuseSettings(),
  });

  final String serverUrl;
  final String apiKey;
  final String userId;
  final String musicLibraryId;
  final String musicLibraryName;
  final String cacheLocation;
  final int maximumCachedTracks;
  final bool wifiOnlySync;
  final AudioMuseSettings audioMuse;

  JellyfinSettings copyWith({
    String? serverUrl,
    String? apiKey,
    String? userId,
    String? musicLibraryId,
    String? musicLibraryName,
    String? cacheLocation,
    int? maximumCachedTracks,
    bool? wifiOnlySync,
    AudioMuseSettings? audioMuse,
  }) {
    return JellyfinSettings(
      serverUrl: serverUrl ?? this.serverUrl,
      apiKey: apiKey ?? this.apiKey,
      userId: userId ?? this.userId,
      musicLibraryId: musicLibraryId ?? this.musicLibraryId,
      musicLibraryName: musicLibraryName ?? this.musicLibraryName,
      cacheLocation: cacheLocation ?? this.cacheLocation,
      maximumCachedTracks: maximumCachedTracks ?? this.maximumCachedTracks,
      wifiOnlySync: wifiOnlySync ?? this.wifiOnlySync,
      audioMuse: audioMuse ?? this.audioMuse,
    );
  }
}

class JellyfinSettingsValidator {
  static Map<SettingsField, String> validate(JellyfinSettings settings) {
    final errors = <SettingsField, String>{};

    final uri = Uri.tryParse(settings.serverUrl.trim());
    if (settings.serverUrl.trim().isEmpty) {
      errors[SettingsField.serverUrl] = 'required';
    } else if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      errors[SettingsField.serverUrl] = 'invalidUrl';
    }

    if (settings.apiKey.trim().isEmpty) {
      errors[SettingsField.apiKey] = 'required';
    }
    if (settings.userId.trim().isEmpty) {
      errors[SettingsField.userId] = 'required';
    }
    if (settings.musicLibraryId.trim().isEmpty) {
      errors[SettingsField.musicLibrary] = 'required';
    }
    if (settings.cacheLocation.trim().isEmpty) {
      errors[SettingsField.cacheLocation] = 'required';
    }
    if (settings.maximumCachedTracks <= 0) {
      errors[SettingsField.maximumCachedTracks] = 'positiveInteger';
    }

    errors.addAll(validateAudioMuse(settings.audioMuse));
    return errors;
  }

  static Map<SettingsField, String> validateAudioMuse(
    AudioMuseSettings settings,
  ) {
    final errors = <SettingsField, String>{};
    final serverUrl = settings.serverUrl.trim();
    if (serverUrl.isNotEmpty) {
      final uri = Uri.tryParse(serverUrl);
      if (uri == null ||
          (uri.scheme != 'http' && uri.scheme != 'https') ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty) {
        errors[SettingsField.audioMuseServerUrl] = 'invalidUrl';
      }
    } else if (settings.username.trim().isNotEmpty ||
        settings.password.isNotEmpty) {
      errors[SettingsField.audioMuseServerUrl] = 'required';
    }

    if (settings.username.trim().isEmpty != settings.password.isEmpty) {
      if (settings.username.trim().isEmpty) {
        errors[SettingsField.audioMuseUsername] = 'required';
      }
      if (settings.password.isEmpty) {
        errors[SettingsField.audioMusePassword] = 'required';
      }
    }
    return errors;
  }

  static String normalizeServerUrl(String value) {
    final uri = Uri.parse(value.trim());
    return uri.toString().replaceFirst(RegExp(r'/+$'), '');
  }
}
