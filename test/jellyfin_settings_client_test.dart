import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/features/settings/data/jellyfin_settings_client.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

void main() {
  test('sends Jellyfin MediaBrowser Authorization header', () async {
    Map<String, dynamic>? requestHeaders;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestHeaders = options.headers;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: const {'Items': []},
              ),
            );
          },
        ),
      );
    final client = JellyfinSettingsClient(dio: dio);

    await client.getMusicLibraries(
      const JellyfinSettings(
        serverUrl: 'https://jellyfin.example.com',
        apiKey: 'secret+/=, key',
        userId: 'user-id',
      ),
    );

    expect(
      requestHeaders?['Authorization'],
      'MediaBrowser Client="JellyFit", Version="1.0.0", '
      'Token="secret%2B%2F%3D%2C%20key"',
    );
    expect(requestHeaders?.containsKey('X-Emby-Token'), isFalse);
  });

  test(
    'maps Jellyfin audio items including BPM and duration metadata',
    () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'Items': [
                      {
                        'Id': 'track-1',
                        'Name': 'Running Song',
                        'Artists': ['The Band'],
                        'Album': 'Album',
                        'RunTimeTicks': 1850000000,
                        'Bpm': 128,
                        'Container': 'mp3',
                      },
                      {
                        'Id': 'track-2',
                        'Name': 'Second Song',
                        'Artists': ['Another Band'],
                        'Album': 'Other Album',
                        'Tags': ['BPM: 99'],
                      },
                    ],
                    'TotalRecordCount': 2,
                  },
                ),
              );
            },
          ),
        );
      final client = JellyfinSettingsClient(dio: dio);

      final songs = await client.getMusicTracks(
        const JellyfinSettings(
          serverUrl: 'https://jellyfin.example.com',
          apiKey: 'secret',
          userId: 'user-id',
          musicLibraryId: 'music-id',
        ),
      );

      expect(songs, hasLength(2));
      expect(songs.first.itemId, 'track-1');
      expect(songs.first.duration, '3:05');
      expect(songs.first.bpm, 128);
      expect(songs.first.audioExtension, 'mp3');
      expect(songs.last.bpm, 99);
    },
  );

  test(
    'can request selected Jellyfin item metadata for a live smoke check',
    () async {
      Map<String, dynamic>? queryParameters;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              queryParameters = options.queryParameters;
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: const {
                    'Items': [
                      {'Id': 'track-1', 'Name': 'Track'},
                    ],
                    'TotalRecordCount': 1,
                  },
                ),
              );
            },
          ),
        );
      final client = JellyfinSettingsClient(dio: dio);

      final tracks = await client.getMusicTracks(
        const JellyfinSettings(
          serverUrl: 'https://jellyfin.example.com',
          apiKey: 'secret',
          userId: 'user-id',
          musicLibraryId: 'music-library',
        ),
        itemIds: const ['track-1'],
      );

      expect(tracks, hasLength(1));
      expect(queryParameters?['Ids'], 'track-1');
      expect(queryParameters?['ParentId'], 'music-library');
    },
  );
}
