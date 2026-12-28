import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/features/cache/data/cache_audio_file_store.dart';
import 'package:jellyfit/features/cache/data/cache_database.dart';
import 'package:jellyfit/features/cache/data/drift_cache_repository.dart';
import 'package:jellyfit/features/cache/domain/cache_sync_service.dart';
import 'package:jellyfit/features/settings/data/audiomuse_settings_client.dart';
import 'package:jellyfit/features/settings/data/jellyfin_settings_client.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

void main() {
  test(
    'Jellyfin and AudioMuse HTTP sync keeps Jellyfin BPM authoritative',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final cacheDirectory = await Directory.systemTemp.createTemp('jellyfit-');
      final database = CacheDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async {
        await server.close(force: true);
        await database.close();
        await cacheDirectory.delete(recursive: true);
      });

      var audiomuseRequestCount = 0;
      var audiomuseIds = '';
      var audioMuseCookieReceived = false;
      var downloadRequestCount = 0;
      final serverSubscription = server.listen((request) async {
        final path = request.uri.path;
        if (request.method == 'GET' && path == '/Users/user-id/Items') {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'TotalRecordCount': 2,
              'Items': [
                {
                  'Id': 'jellyfin-bpm',
                  'Name': 'Jellyfin BPM',
                  'Artists': ['Artist'],
                  'Album': 'Album',
                  'Bpm': 120,
                  'Container': 'mp3',
                },
                {
                  'Id': 'audiomuse-bpm',
                  'Name': 'AudioMuse BPM',
                  'Artists': ['Artist'],
                  'Album': 'Album',
                  'Container': 'flac',
                },
              ],
            }),
          );
        } else if (request.method == 'POST' && path == '/auth') {
          request.response.headers.contentType = ContentType.json;
          request.response.headers.add(
            HttpHeaders.setCookieHeader,
            'API_TOKEN=test-session; HttpOnly; Path=/',
          );
          request.response.write(jsonEncode({'success': true}));
        } else if (request.method == 'GET' && path == '/api/sync') {
          audiomuseRequestCount++;
          audiomuseIds = request.uri.queryParameters['ids'] ?? '';
          expect(request.uri.queryParameters['include_embeddings'], 'false');
          audioMuseCookieReceived =
              request.headers.value(HttpHeaders.cookieHeader) ==
              'API_TOKEN=test-session';
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'has_more': false,
              'next_page': null,
              'tracks': [
                {'id': 'audiomuse-bpm', 'title': 'AudioMuse BPM', 'artist': 'Artist', 'tempo': 144.23},
              ],
            }),
          );
        } else if (request.method == 'GET' &&
            path.startsWith('/Items/') &&
            path.endsWith('/Download')) {
          downloadRequestCount++;
          request.response.headers.contentType = ContentType.binary;
          request.response.contentLength = 3;
          request.response.add([1, 2, 3]);
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
        await request.response.close();
      });
      addTearDown(serverSubscription.cancel);

      final baseUrl = 'http://${server.address.address}:${server.port}';
      const settings = JellyfinSettings(
        serverUrl: 'http://placeholder',
        apiKey: 'test-key',
        userId: 'user-id',
        musicLibraryId: 'music-library',
        cacheLocation: '',
        audioMuse: AudioMuseSettings(
          serverUrl: 'http://placeholder',
          username: 'test-user',
          password: 'test-password',
        ),
      );
      final actualSettings = settings.copyWith(
        serverUrl: baseUrl,
        cacheLocation: cacheDirectory.path,
        audioMuse: AudioMuseSettings(
          serverUrl: baseUrl,
          username: settings.audioMuse.username,
          password: settings.audioMuse.password,
        ),
      );
      final service = CacheSyncService(
        cacheRepository: DriftCacheRepository(database),
        jellyfinClient: JellyfinSettingsClient(dio: Dio()),
        audioMuseClient: AudioMuseSettingsClient(dio: Dio()),
        audioFileStore: CacheAudioFileStore(),
        networkMonitor: _OnlineWifi(),
      );

      final result = await service.synchronize(
        settings: actualSettings,
        onProgress: (_, _) {},
      );

      final songs = await DriftCacheRepository(
        database,
      ).watchCachedSongs().first;
      expect(result.status, CacheSyncStatus.succeeded);
      expect(
        {for (final song in songs) song.title: song.bpm},
        {'Jellyfin BPM': 120, 'AudioMuse BPM': 144},
      );
      expect(songs.every((song) => song.localAudioUri != null), isTrue);
      expect(audiomuseRequestCount, 1);
      // expect(audiomuseIds, 'audiomuse-bpm'); // No longer passing IDs
      expect(audioMuseCookieReceived, isTrue);
      expect(downloadRequestCount, 2);
    },
  );
}

class _OnlineWifi implements CacheNetworkMonitor {
  @override
  Future<bool> hasNetwork() async => true;

  @override
  Future<bool> hasWifi() async => true;
}
