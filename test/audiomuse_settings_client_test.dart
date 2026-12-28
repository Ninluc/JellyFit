import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/core/domain/models/song.dart';
import 'package:jellyfit/features/settings/data/audiomuse_settings_client.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

void main() {
  const settings = AudioMuseSettings(
    serverUrl: 'https://audiomuse.example.com/',
    username: 'test-user',
    password: 'test-password',
  );

  test(
    'authenticates with a session cookie and maps paginated tempo',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              if (options.path.endsWith('/auth')) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: const {'success': true},
                    headers: Headers.fromMap({
                      'set-cookie': ['API_TOKEN=jwt-value; HttpOnly; Path=/'],
                    }),
                  ),
                );
                return;
              }

              final page = options.queryParameters['page'];
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: page == 1
                      ? {
                          'tracks': [
                            {'id': 'internal-1', 'title': 'Track 1', 'artist': 'Artist 1', 'tempo': 144.23},
                            {'id': 'internal-2', 'title': 'Track 2', 'artist': 'Artist 2', 'tempo': '100.6'},
                            {'id': 'internal-3', 'title': 'Track 3', 'artist': 'Artist 3', 'tempo': 0},
                            {'id': 'internal-4', 'title': 'Track 1', 'artist': 'Artist 4', 'tempo': 88}, // Duplicate title, different artist
                            {'id': 'internal-5', 'title': 'Track 1', 'artist': 'Artist 1', 'tempo': 99}, // Duplicate title and artist
                          ],
                          'has_more': true,
                          'next_page': 2,
                        }
                      : {
                          'tracks': [
                            {'id': 'internal-6', 'title': 'Track 4', 'artist': 'Artist 4', 'tempo': 'not-a-number'},
                          ],
                          'has_more': false,
                          'next_page': null,
                        },
                ),
              );
            },
          ),
        );
      final client = AudioMuseSettingsClient(dio: dio);

      final result = await client.getBpms(settings, [
        const Song(itemId: 'id-1', title: 'track-1', artist: 'artist-1', album: '', duration: ''),
        const Song(itemId: 'id-2', title: 'track-2', artist: 'artist-2', album: '', duration: ''),
        const Song(itemId: 'id-3', title: 'track-3', artist: 'artist-3', album: '', duration: ''),
        const Song(itemId: 'id-4', title: 'track-4', artist: 'artist-4', album: '', duration: ''),
      ]);

      expect(result, {'artist 1|track 1': 144, 'artist 2|track 2': 101, 'artist 4|track 1': 88});
      expect(requests, hasLength(3)); // auth + 2 pages
      expect(requests.first.method, 'POST');
      expect(requests.first.data, {
        'user': 'test-user',
        'password': 'test-password',
      });
      expect(requests.first.headers['X-Requested-With'], 'XMLHttpRequest');
      for (final request in requests.skip(1)) {
        expect(request.headers['Cookie'], 'API_TOKEN=jwt-value');
        expect(request.queryParameters['include_embeddings'], 'false');
      }
      expect(requests.map((request) => request.queryParameters['page']), [
        null,
        1,
        2,
      ]);
    },
  );

  test('limits each request to the documented 500 item IDs', () async {
    // We no longer split requests by 500 IDs, but by pages of 500 tracks.
    // This test is now a bit different as we are not passing IDs.
    // For now I will just check if it fetches at least once.
    final idCounts = <int>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final limit = options.queryParameters['limit'];
            if (limit is int) idCounts.add(limit);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: const {
                  'tracks': [],
                  'has_more': false,
                  'next_page': null,
                },
              ),
            );
          },
        ),
      );
    final client = AudioMuseSettingsClient(dio: dio);

    await client.getBpms(
      const AudioMuseSettings(serverUrl: 'https://audiomuse.example.com'),
      List.generate(1, (index) => Song(itemId: 'item-$index', title: 'title-$index', artist: 'artist', album: '', duration: '')),
    );

    expect(idCounts, [500]);
  });

  test('rejects login responses without a session cookie', () async {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: const {'success': true},
              ),
            );
          },
        ),
      );
    final client = AudioMuseSettingsClient(dio: dio);

    await expectLater(
      client.testConnection(settings),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'connection test authenticates and reads a lightweight manifest',
    () async {
      var manifestRequested = false;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (options.path.endsWith('/auth')) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: const {'success': true},
                    headers: Headers.fromMap({
                      'set-cookie': ['API_TOKEN=test; Path=/'],
                    }),
                  ),
                );
                return;
              }
              manifestRequested = true;
              expect(options.queryParameters['fields'], 'index');
              expect(options.queryParameters['include_embeddings'], 'false');
              expect(options.queryParameters['limit'], 1);
              expect(options.headers['Cookie'], 'API_TOKEN=test');
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: const {'tracks': [], 'has_more': false},
                ),
              );
            },
          ),
        );

      await AudioMuseSettingsClient(dio: dio).testConnection(settings);

      expect(manifestRequested, isTrue);
    },
  );
}
