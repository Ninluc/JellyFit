import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/jellyfin_settings.dart';

abstract interface class SettingsStore {
  Future<JellyfinSettings> load();

  Future<void> save(JellyfinSettings settings);
}

class SettingsRepository implements SettingsStore {
  SettingsRepository({
    SharedPreferencesAsync? preferences,
    FlutterSecureStorage? secureStorage,
  }) : _preferences = preferences ?? SharedPreferencesAsync(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _serverUrlKey = 'jellyfit.serverUrl';
  static const _userIdKey = 'jellyfit.userId';
  static const _libraryIdKey = 'jellyfit.musicLibraryId';
  static const _libraryNameKey = 'jellyfit.musicLibraryName';
  static const _cacheLocationKey = 'jellyfit.cacheLocation';
  static const _maximumTracksKey = 'jellyfit.maximumCachedTracks';
  static const _wifiOnlyKey = 'jellyfit.wifiOnlySync';
  static const _apiKeyKey = 'jellyfit.apiKey';

  final SharedPreferencesAsync _preferences;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<JellyfinSettings> load() async {
    final apiKey = await _secureStorage.read(key: _apiKeyKey) ?? '';
    return JellyfinSettings(
      serverUrl: await _preferences.getString(_serverUrlKey) ?? '',
      apiKey: apiKey,
      userId: await _preferences.getString(_userIdKey) ?? '',
      musicLibraryId: await _preferences.getString(_libraryIdKey) ?? '',
      musicLibraryName: await _preferences.getString(_libraryNameKey) ?? '',
      cacheLocation: await _preferences.getString(_cacheLocationKey) ?? '',
      maximumCachedTracks: await _preferences.getInt(_maximumTracksKey) ?? 500,
      wifiOnlySync: await _preferences.getBool(_wifiOnlyKey) ?? true,
    );
  }

  @override
  Future<void> save(JellyfinSettings settings) async {
    await _secureStorage.write(key: _apiKeyKey, value: settings.apiKey);
    await _preferences.setString(_serverUrlKey, settings.serverUrl);
    await _preferences.setString(_userIdKey, settings.userId);
    await _preferences.setString(_libraryIdKey, settings.musicLibraryId);
    await _preferences.setString(_libraryNameKey, settings.musicLibraryName);
    await _preferences.setString(_cacheLocationKey, settings.cacheLocation);
    await _preferences.setInt(_maximumTracksKey, settings.maximumCachedTracks);
    await _preferences.setBool(_wifiOnlyKey, settings.wifiOnlySync);
  }
}
