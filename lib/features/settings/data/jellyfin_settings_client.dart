import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/domain/models/song.dart';
import '../domain/jellyfin_settings.dart';

class JellyfinAudioDownload {
  const JellyfinAudioDownload({
    required this.bytes,
    required this.contentLength,
  });

  final Stream<List<int>> bytes;
  final int? contentLength;
}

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

  Future<List<JellyfinMusicLibrary>> getMusicLibraries(JellyfinSettings settings) async {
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

  Future<List<Song>> getMusicTracks(
    JellyfinSettings settings, {
    List<String>? itemIds,
  }) async {
    if (itemIds != null && itemIds.isEmpty) return const [];
    final baseUrl = JellyfinSettingsValidator.normalizeServerUrl(
      settings.serverUrl,
    );
    final songs = <Song>[];
    var startIndex = 0;
    const pageSize = 200;

    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        '$baseUrl/Users/${Uri.encodeComponent(settings.userId)}/Items',
        queryParameters: {
          'ParentId': settings.musicLibraryId,
          'Recursive': true,
          'IncludeItemTypes': 'Audio',
          'Fields': 'Genres,MediaSources,ProviderIds,Tags,ImageTags',
          'StartIndex': startIndex,
          'Limit': pageSize,
          if (itemIds != null) 'Ids': itemIds.join(','),
        },
        options: Options(
          headers: {
            'Authorization': _authorizationHeader(settings.apiKey),
            'Accept': 'application/json',
          },
          validateStatus: (status) =>
              status != null && status >= 200 && status < 300,
        ),
      );

      final responseData = response.data;
      final items = responseData?['Items'];
      if (items is! List) {
        throw const FormatException('Jellyfin returned an invalid item list.');
      }

      final page = items.whereType<Map<String, dynamic>>().map(_mapTrack);
      songs.addAll(page);
      startIndex += items.length;

      final totalCount = _readInt(responseData?['TotalRecordCount']);
      if (itemIds != null ||
          items.isEmpty ||
          items.length < pageSize ||
          (totalCount != null && startIndex >= totalCount)) {
        break;
      }
    }

    return songs;
  }

  Future<JellyfinAudioDownload> downloadTrack(
    JellyfinSettings settings,
    String itemId,
    CancelToken cancelToken,
  ) async {
    final baseUrl = JellyfinSettingsValidator.normalizeServerUrl(
      settings.serverUrl,
    );
    final response = await _dio.get<ResponseBody>(
      '$baseUrl/Items/${Uri.encodeComponent(itemId)}/Download',
      options: Options(
        responseType: ResponseType.stream,
        receiveTimeout: const Duration(minutes: 2),
        headers: {'Authorization': _authorizationHeader(settings.apiKey)},
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
      cancelToken: cancelToken,
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('Jellyfin returned an empty audio response.');
    }
    return JellyfinAudioDownload(
      bytes: body.stream,
      contentLength: int.tryParse(
        response.headers.value(Headers.contentLengthHeader) ?? '',
      ),
    );
  }

  Future<Uint8List> downloadArtwork(
      JellyfinSettings settings,
      String itemId,
      String imageType,
      CancelToken cancelToken,
      ) async {
    final baseUrl = JellyfinSettingsValidator.normalizeServerUrl(settings.serverUrl);
    final response = await _dio.get<ResponseBody>(
      '$baseUrl/Items/${Uri.encodeComponent(itemId)}/Images/${Uri.encodeComponent(imageType)}',
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Authorization': _authorizationHeader(settings.apiKey)},
      ),
      cancelToken: cancelToken,
    );

    final chunks = await response.data!.stream.toList();
    return Uint8List.fromList(chunks.expand((x) => x).toList());
  }

  static int? parseBpm(Map<String, dynamic> item) {
    final directValue = _readInt(item['Bpm'] ?? item['BPM'] ?? item['bpm']);
    if (directValue != null && directValue > 0) return directValue;

    final tags = item['Tags'];
    if (tags is! List) return null;
    for (final tag in tags.whereType<String>()) {
      final match = RegExp(
        r'^\s*bpm\s*[:=]\s*(\d{1,3})\s*$',
        caseSensitive: false,
      ).firstMatch(tag);
      final bpm = int.tryParse(match?.group(1) ?? '');
      if (bpm != null && bpm > 0) return bpm;
    }
    return null;
  }

  static Song _mapTrack(Map<String, dynamic> item) {
    final id = item['Id']?.toString() ?? '';

    if (id.isEmpty) {
      throw const FormatException(
        'Jellyfin returned an audio item without ID.',
      );
    }
    final runtimeTicks = _readInt(item['RunTimeTicks']);
    final seconds = runtimeTicks == null
        ? null
        : (runtimeTicks / 10000000).round();
    final artists = item['Artists'];
    final artist = artists is List && artists.isNotEmpty
        ? artists.first.toString()
        : item['AlbumArtist']?.toString() ?? '';

    final mediaSources = item['MediaSources'];
    final firstMediaSource = mediaSources is List && mediaSources.isNotEmpty
        ? mediaSources.first
        : null;
    final mediaContainer = firstMediaSource is Map
        ? firstMediaSource['Container']?.toString()
        : null;
    final container = (item['Container']?.toString() ?? mediaContainer)
        ?.split(',')
        .first
        .split('.')
        .last
        .trim();

    return Song(
      itemId: id,
      title: item['Name']?.toString() ?? '',
      artist: artist,
      album: item['Album']?.toString() ?? '',
      duration: _formatDuration(seconds),
      durationSeconds: seconds,
      bpm: parseBpm(item),
      audioExtension: container,
    );
  }

  static int? _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String _formatDuration(int? seconds) {
    if (seconds == null || seconds < 0) return '0:00';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainingSeconds = seconds % 60;
    final paddedSeconds = remainingSeconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
    }
    return '$minutes:$paddedSeconds';
  }

  static String _authorizationHeader(String token) {
    return 'MediaBrowser '
        'Client="${Uri.encodeComponent(_clientName)}", '
        'Version="${Uri.encodeComponent(_clientVersion)}", '
        'Token="${Uri.encodeComponent(token)}"';
  }
}
