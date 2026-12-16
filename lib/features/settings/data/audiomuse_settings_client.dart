import 'package:dio/dio.dart';

import '../domain/jellyfin_settings.dart';

class AudioMuseSettingsClient {
  AudioMuseSettingsClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  static const _maximumIdsPerRequest = 500;
  final Dio _dio;

  Future<void> testConnection(AudioMuseSettings settings) async {
    final validationErrors = JellyfinSettingsValidator.validateAudioMuse(
      settings,
    );
    if (validationErrors.isNotEmpty || settings.serverUrl.trim().isEmpty) {
      throw const FormatException('AudioMuse settings are incomplete.');
    }
    final baseUrl = _normalizeServerUrl(settings.serverUrl);
    final cookie = await _authenticate(baseUrl, settings);
    final response = await _dio.get<Map<String, dynamic>>(
      '$baseUrl/api/sync',
      queryParameters: const {
        'fields': 'index',
        'include_embeddings': 'false',
        'page': 1,
        'limit': 1,
      },
      options: _requestOptions(cookie),
    );
    _readTracks(response.data);
  }

  Future<Map<String, int>> getBpms(
    AudioMuseSettings settings,
    Iterable<String> itemIds,
  ) async {
    final validationErrors = JellyfinSettingsValidator.validateAudioMuse(
      settings,
    );
    if (validationErrors.isNotEmpty || settings.serverUrl.trim().isEmpty) {
      throw const FormatException('AudioMuse settings are incomplete.');
    }

    final ids = itemIds.map((id) => id.trim()).where((id) => id.isNotEmpty);
    final uniqueIds = ids.toSet().toList()..sort();
    if (uniqueIds.isEmpty) return const {};

    final baseUrl = _normalizeServerUrl(settings.serverUrl);
    final cookie = await _authenticate(baseUrl, settings);
    final bpms = <String, int>{};
    for (
      var start = 0;
      start < uniqueIds.length;
      start += _maximumIdsPerRequest
    ) {
      final end = (start + _maximumIdsPerRequest).clamp(0, uniqueIds.length);
      final batch = uniqueIds.sublist(start, end);
      var page = 1;
      final visitedPages = <int>{};
      while (true) {
        if (!visitedPages.add(page)) {
          throw const FormatException('AudioMuse returned a repeated page.');
        }
        final response = await _dio.get<Map<String, dynamic>>(
          '$baseUrl/api/sync',
          queryParameters: {
            'ids': batch.join(','),
            'include_embeddings': 'false',
            'page': page,
            'limit': _maximumIdsPerRequest,
          },
          options: _requestOptions(cookie),
        );
        final body = response.data;
        final tracks = _readTracks(body);
        for (final track in tracks) {
          final id = track['id']?.toString();
          final bpm = _parseTempo(track['tempo']);
          if (id != null && batch.contains(id) && bpm != null) {
            bpms[id] = bpm;
          }
        }

        if (body?['has_more'] != true) break;
        final nextPage = _readInt(body?['next_page']);
        if (nextPage == null || nextPage <= page) {
          throw const FormatException(
            'AudioMuse returned an invalid next page.',
          );
        }
        page = nextPage;
      }
    }
    return bpms;
  }

  Future<String?> _authenticate(
    String baseUrl,
    AudioMuseSettings settings,
  ) async {
    final username = settings.username.trim();
    if (username.isEmpty && settings.password.isEmpty) return null;

    final response = await _dio.post<Object?>(
      '$baseUrl/auth',
      data: {'user': username, 'password': settings.password},
      options: Options(
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Requested-With': 'XMLHttpRequest',
        },
        followRedirects: false,
        validateStatus: (status) =>
            status != null &&
            (status == 404 || (status >= 200 && status < 400)),
      ),
    );

    if (response.statusCode == 404) {
      return null;
    }
    final cookieParts = <String>[];
    for (final header in response.headers['set-cookie'] ?? const <String>[]) {
      final pair = header.split(';').first.trim();
      final separator = pair.indexOf('=');
      if (separator > 0) cookieParts.add(pair);
    }
    if (cookieParts.isEmpty) {
      throw const FormatException(
        'AudioMuse authentication did not return a session cookie.',
      );
    }
    return cookieParts.join('; ');
  }

  Options _requestOptions(String? cookie) {
    return Options(
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        'Cookie': ?cookie,
      },
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
    );
  }

  List<Map<String, dynamic>> _readTracks(Map<String, dynamic>? body) {
    final tracks = body?['tracks'];
    if (tracks is! List) {
      throw const FormatException('AudioMuse returned an invalid track list.');
    }
    return tracks.whereType<Map<String, dynamic>>().toList();
  }

  int? _parseTempo(Object? value) {
    final tempo = value is num ? value.toDouble() : double.tryParse('$value');
    if (tempo == null || !tempo.isFinite || tempo <= 0) return null;
    final bpm = tempo.round();
    return bpm > 0 ? bpm : null;
  }

  int? _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  String _normalizeServerUrl(String value) {
    final uri = Uri.parse(value.trim());
    return uri.toString().replaceFirst(RegExp(r'/+$'), '');
  }
}
