import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/jellyfin_settings_client.dart';
import '../../data/audiomuse_settings_client.dart';
import '../../data/settings_repository.dart';
import '../../domain/jellyfin_settings.dart';

final settingsRepositoryProvider = Provider<SettingsStore>((ref) {
  return SettingsRepository();
});

final jellyfinSettingsClientProvider = Provider<JellyfinSettingsClient>((ref) {
  return JellyfinSettingsClient();
});

final audioMuseSettingsClientProvider = Provider<AudioMuseSettingsClient>((
  ref,
) {
  return AudioMuseSettingsClient();
});

final appSupportDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getApplicationSupportDirectory,
);

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

class SettingsState {
  const SettingsState({
    required this.settings,
    this.libraries = const [],
    this.validationErrors = const {},
    this.isTesting = false,
    this.isSaving = false,
    this.message,
  });

  final JellyfinSettings settings;
  final List<JellyfinMusicLibrary> libraries;
  final Map<SettingsField, String> validationErrors;
  final bool isTesting;
  final bool isSaving;
  final String? message;

  SettingsState copyWith({
    JellyfinSettings? settings,
    List<JellyfinMusicLibrary>? libraries,
    Map<SettingsField, String>? validationErrors,
    bool? isTesting,
    bool? isSaving,
    String? message,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      libraries: libraries ?? this.libraries,
      validationErrors: validationErrors ?? this.validationErrors,
      isTesting: isTesting ?? this.isTesting,
      isSaving: isSaving ?? this.isSaving,
      message: message,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() async {
    var settings = await ref.read(settingsRepositoryProvider).load();
    if (settings.cacheLocation.isEmpty) {
      final directory = await ref.read(appSupportDirectoryProvider)();
      settings = settings.copyWith(
        cacheLocation: '${directory.path}${Platform.pathSeparator}music',
      );
    }

    return SettingsState(settings: settings);
  }

  void updateSettings(JellyfinSettings settings) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(settings: settings, validationErrors: {}),
    );
  }

  Future<bool> save(JellyfinSettings settings) async {
    var normalized = settings;
    final errors = JellyfinSettingsValidator.validate(normalized);
    if (errors.isEmpty && normalized.serverUrl.isNotEmpty) {
      normalized = normalized.copyWith(
        serverUrl: JellyfinSettingsValidator.normalizeServerUrl(
          normalized.serverUrl,
        ),
        audioMuse: AudioMuseSettings(
          serverUrl: normalized.audioMuse.serverUrl.trim().isEmpty
              ? ''
              : JellyfinSettingsValidator.normalizeServerUrl(
                  normalized.audioMuse.serverUrl,
                ),
          username: normalized.audioMuse.username,
          password: normalized.audioMuse.password,
        ),
      );
    } else if (errors.isEmpty &&
        normalized.audioMuse.serverUrl.trim().isNotEmpty) {
      normalized = normalized.copyWith(
        audioMuse: AudioMuseSettings(
          serverUrl: JellyfinSettingsValidator.normalizeServerUrl(
            normalized.audioMuse.serverUrl,
          ),
          username: normalized.audioMuse.username,
          password: normalized.audioMuse.password,
        ),
      );
    }

    final current = state.value;
    if (current == null) return false;
    if (errors.isNotEmpty) {
      state = AsyncData(
        current.copyWith(
          settings: normalized,
          validationErrors: errors,
          message: 'invalidSettings',
        ),
      );
      return false;
    }

    state = AsyncData(
      current.copyWith(
        settings: normalized,
        isSaving: true,
        validationErrors: {},
        message: null,
      ),
    );
    try {
      await ref.read(settingsRepositoryProvider).save(normalized);
      final saved = state.value;
      if (saved != null) {
        state = AsyncData(
          saved.copyWith(
            settings: normalized,
            isSaving: false,
            message: 'settingsSaved',
          ),
        );
      }
      return true;
    } catch (_) {
      final failed = state.value;
      if (failed != null) {
        state = AsyncData(
          failed.copyWith(isSaving: false, message: 'settingsSaveFailed'),
        );
      }
      return false;
    }
  }

  Future<bool> testConnection(JellyfinSettings settings) async {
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
    final current = state.value;
    if (current == null) return false;
    if (errors.isNotEmpty) {
      state = AsyncData(
        current.copyWith(
          settings: settings,
          validationErrors: errors,
          message: 'invalidSettings',
        ),
      );
      return false;
    }

    state = AsyncData(
      current.copyWith(
        settings: settings,
        isTesting: true,
        validationErrors: {},
        message: null,
      ),
    );
    try {
      final libraries = await ref
          .read(jellyfinSettingsClientProvider)
          .getMusicLibraries(settings);
      final tested = state.value;
      if (tested != null) {
        state = AsyncData(
          tested.copyWith(
            libraries: libraries,
            isTesting: false,
            message: 'connectionSuccessful',
          ),
        );
      }
      return true;
    } catch (_) {
      final failed = state.value;
      if (failed != null) {
        state = AsyncData(
          failed.copyWith(isTesting: false, message: 'connectionFailed'),
        );
      }
      return false;
    }
  }

  Future<bool> testAudioMuseConnection(AudioMuseSettings settings) async {
    final errors = JellyfinSettingsValidator.validateAudioMuse(settings);
    if (settings.serverUrl.trim().isEmpty) {
      errors[SettingsField.audioMuseServerUrl] = 'required';
    }

    final current = state.value;
    if (current == null) return false;
    if (errors.isNotEmpty) {
      state = AsyncData(
        current.copyWith(validationErrors: errors, message: 'invalidSettings'),
      );
      return false;
    }

    state = AsyncData(
      current.copyWith(isTesting: true, validationErrors: {}, message: null),
    );
    try {
      await ref.read(audioMuseSettingsClientProvider).testConnection(settings);
      final tested = state.value;
      if (tested != null) {
        state = AsyncData(
          tested.copyWith(
            isTesting: false,
            message: 'audioMuseConnectionSuccessful',
          ),
        );
      }
      return true;
    } catch (_) {
      final failed = state.value;
      if (failed != null) {
        state = AsyncData(
          failed.copyWith(
            isTesting: false,
            message: 'audioMuseConnectionFailed',
          ),
        );
      }
      return false;
    }
  }
}
