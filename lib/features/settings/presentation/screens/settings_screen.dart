import 'package:android_file_picker/android_file_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/jellyfin_settings.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _serverController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _userIdController = TextEditingController();
  final _audioMuseServerController = TextEditingController();
  final _audioMuseUsernameController = TextEditingController();
  final _audioMusePasswordController = TextEditingController();
  final _cacheController = TextEditingController();
  final _maxTracksController = TextEditingController();
  bool _initialized = false;
  bool _wifiOnly = true;
  String _libraryId = '';
  String _libraryName = '';

  @override
  void dispose() {
    _serverController.dispose();
    _apiKeyController.dispose();
    _userIdController.dispose();
    _audioMuseServerController.dispose();
    _audioMuseUsernameController.dispose();
    _audioMusePasswordController.dispose();
    _cacheController.dispose();
    _maxTracksController.dispose();
    super.dispose();
  }

  JellyfinSettings _currentSettings() {
    return JellyfinSettings(
      serverUrl: _serverController.text.trim(),
      apiKey: _apiKeyController.text.trim(),
      userId: _userIdController.text.trim(),
      musicLibraryId: _libraryId,
      musicLibraryName: _libraryName,
      cacheLocation: _cacheController.text.trim(),
      maximumCachedTracks: int.tryParse(_maxTracksController.text.trim()) ?? 0,
      wifiOnlySync: _wifiOnly,
      audioMuse: AudioMuseSettings(
        serverUrl: _audioMuseServerController.text.trim(),
        username: _audioMuseUsernameController.text.trim(),
        password: _audioMusePasswordController.text,
      ),
    );
  }

  Future<void> _pickCacheDirectory() async {
    try {
      final selected = await FilePicker.pickDirectory(
        dialogTitle: AppLocalizations.of(context)!.chooseCacheLocation,
        androidOptions: const FilePickerAndroidOptions(
          safOptions: AndroidSAFOptions(
            grant: AndroidSAFGrant.lifetime,
            accessMode: AndroidSAFAccessMode.readWrite,
            persistGrant: true,
            copyToCache: false,
          ),
        ),
      );
      if (selected != null && mounted) {
        setState(() {
          _cacheController.text = selected.scheme == 'file'
              ? selected.toFilePath()
              : selected.toString();
        });
      }
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.cacheFolderPickerFailed,
            ),
          ),
        );
      }
    }
  }

  String _validationText(
    AppLocalizations localizations,
    Map<SettingsField, String> errors,
    SettingsField field,
  ) {
    final error = errors[field];
    if (error == null) return '';
    if (error == 'invalidUrl') return localizations.invalidServerUrl;
    if (error == 'positiveInteger') {
      return localizations.positiveTrackCount;
    }
    return localizations.requiredSetting;
  }

  String _messageText(AppLocalizations localizations, String? message) {
    return switch (message) {
      'invalidSettings' => localizations.invalidSettings,
      'settingsSaved' => localizations.settingsSaved,
      'settingsSaveFailed' => localizations.settingsSaveFailed,
      'connectionSuccessful' => localizations.connectionSuccessful,
      'connectionFailed' => localizations.connectionFailed,
      'audioMuseConnectionSuccessful' =>
        localizations.audioMuseConnectionSuccessful,
      'audioMuseConnectionFailed' => localizations.audioMuseConnectionFailed,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final state = ref.watch(settingsProvider);

    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          Center(child: Text(localizations.settingsLoadFailed)),
      data: (settingsState) {
        if (!_initialized) {
          final settings = settingsState.settings;
          _serverController.text = settings.serverUrl;
          _apiKeyController.text = settings.apiKey;
          _userIdController.text = settings.userId;
          _audioMuseServerController.text = settings.audioMuse.serverUrl;
          _audioMuseUsernameController.text = settings.audioMuse.username;
          _audioMusePasswordController.text = settings.audioMuse.password;
          _cacheController.text = settings.cacheLocation;
          _maxTracksController.text = settings.maximumCachedTracks.toString();
          _wifiOnly = settings.wifiOnlySync;
          _libraryId = settings.musicLibraryId;
          _libraryName = settings.musicLibraryName;
          _initialized = true;
        }

        final errors = settingsState.validationErrors;
        final message = _messageText(localizations, settingsState.message);
        if (message.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          });
        }

        final selectedLibraryExists = settingsState.libraries.any(
          (library) => library.id == _libraryId,
        );

        return ListView(
          key: const ValueKey('settings-screen'),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              localizations.jellyfin,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('jellyfin-server-url'),
              controller: _serverController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: localizations.jellyfinServer,
                hintText: 'https://jellyfin.example.com',
                helperText: localizations.serverUrlGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.serverUrl,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.serverUrl,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('jellyfin-api-key'),
              controller: _apiKeyController,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: localizations.apiKey,
                helperText: localizations.apiKeyGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.apiKey,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.apiKey,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('jellyfin-user-id'),
              controller: _userIdController,
              decoration: InputDecoration(
                labelText: localizations.userId,
                helperText: localizations.userIdGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.userId,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.userId,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const ValueKey('jellyfin-music-library'),
              initialValue: selectedLibraryExists ? _libraryId : null,
              decoration: InputDecoration(
                labelText: localizations.musicLibrary,
                helperText: localizations.musicLibraryGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.musicLibrary,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.musicLibrary,
                      ),
              ),
              items: settingsState.libraries
                  .map(
                    (library) => DropdownMenuItem(
                      value: library.id,
                      child: Text(library.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                final matches = settingsState.libraries
                    .where((library) => library.id == value)
                    .toList();
                final selected = matches.isEmpty ? null : matches.first;
                setState(() {
                  _libraryId = value ?? '';
                  _libraryName = selected?.name ?? '';
                });
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('test-jellyfin-connection'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: settingsState.isTesting
                  ? null
                  : () => ref
                        .read(settingsProvider.notifier)
                        .testConnection(_currentSettings()),
              icon: settingsState.isTesting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.link_rounded),
              label: Text(localizations.testConnection),
            ),
            const SizedBox(height: 28),
            Text(
              localizations.audioMuse,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('audiomuse-server-url'),
              controller: _audioMuseServerController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: localizations.audioMuseServer,
                hintText: 'https://audiomuse.example.com',
                helperText: localizations.audioMuseServerGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.audioMuseServerUrl,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.audioMuseServerUrl,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('audiomuse-username'),
              controller: _audioMuseUsernameController,
              autofillHints: const [AutofillHints.username],
              decoration: InputDecoration(
                labelText: localizations.audioMuseUsername,
                helperText: localizations.audioMuseCredentialsGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.audioMuseUsername,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.audioMuseUsername,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('audiomuse-password'),
              controller: _audioMusePasswordController,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: localizations.audioMusePassword,
                helperText: localizations.audioMuseCredentialsGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.audioMusePassword,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.audioMusePassword,
                      ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('test-audiomuse-connection'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: settingsState.isTesting
                  ? null
                  : () => ref
                        .read(settingsProvider.notifier)
                        .testAudioMuseConnection(
                          AudioMuseSettings(
                            serverUrl: _audioMuseServerController.text.trim(),
                            username: _audioMuseUsernameController.text.trim(),
                            password: _audioMusePasswordController.text,
                          ),
                        ),
              icon: settingsState.isTesting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.link_rounded),
              label: Text(localizations.testAudioMuseConnection),
            ),
            const SizedBox(height: 28),
            Text(
              localizations.offlineCache,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('cache-location'),
              controller: _cacheController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: localizations.cacheLocation,
                helperText: localizations.cacheLocationGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.cacheLocation,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.cacheLocation,
                      ),
                suffixIcon: IconButton(
                  tooltip: localizations.chooseCacheLocation,
                  onPressed: _pickCacheDirectory,
                  icon: const Icon(Icons.folder_open_rounded),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('maximum-cached-tracks'),
              controller: _maxTracksController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: localizations.maximumCachedTracks,
                helperText: localizations.maximumCachedTracksGuidance,
                errorText:
                    _validationText(
                      localizations,
                      errors,
                      SettingsField.maximumCachedTracks,
                    ).isEmpty
                    ? null
                    : _validationText(
                        localizations,
                        errors,
                        SettingsField.maximumCachedTracks,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                key: const ValueKey('wifi-only-sync'),
                title: Text(localizations.wifiOnlySync),
                subtitle: Text(localizations.wifiOnlySyncGuidance),
                value: _wifiOnly,
                onChanged: (value) => setState(() => _wifiOnly = value),
                secondary: const Icon(Icons.wifi_rounded),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('save-settings'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
              ),
              onPressed: settingsState.isSaving
                  ? null
                  : () => ref
                        .read(settingsProvider.notifier)
                        .save(_currentSettings()),
              icon: settingsState.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(localizations.saveSettings),
            ),
          ],
        );
      },
    );
  }
}
