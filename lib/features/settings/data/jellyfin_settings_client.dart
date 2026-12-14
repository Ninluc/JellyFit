import 'package:dio/dio.dart';

import '../domain/jellyfin_settings.dart';

class JellyfinSettingsClient {
  static const _clientName = 'JellyFit';
  static const _clientVersion = '1.0.0';

  JellyfinSettingsClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Future<List<JellyfinMusicLibrary>> getMusicLibraries(
    JellyfinSettings settings,
  ) async {
    final baseUrl = JellyfinSettingsValidator.normalizeServerUrl(
      settings.serverUrl,
    );
    final response = await _dio.get<Map<String, dynamic>>(
      '$baseUrl/Users/${Uri.encodeComponent(settings.userId)}/Views',
      options: Options(
        headers: {
          'Authorization': _authorizationHeader(settings.apiKey),
          'Accept': 'application/json',
        },
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );

    final items =
        (response.data?['Items'] as List<dynamic>? ?? const <dynamic>[]);
    return items
        .whereType<Map<String, dynamic>>()
        .where((item) {
          final collectionType = item['CollectionType'];
          return collectionType == 'music';
        })
        .map((item) {
          return JellyfinMusicLibrary(
            id: item['Id']?.toString() ?? '',
            name: item['Name']?.toString() ?? '',
          );
        })
        .where((library) => library.id.isNotEmpty)
        .toList();
  }

  Future<void> testConnection(JellyfinSettings settings) async {
    await getMusicLibraries(settings);
  }

  static String _authorizationHeader(String token) {
    return 'MediaBrowser '
        'Client="${Uri.encodeComponent(_clientName)}", '
        'Version="${Uri.encodeComponent(_clientVersion)}", '
        'Token="${Uri.encodeComponent(token)}"';
  }
}
