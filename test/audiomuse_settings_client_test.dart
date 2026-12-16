import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
                            {'id': 'track-1', 'tempo': 144.23},
                            {'id': 'track-2', 'tempo': '100.6'},
                            {'id': 'track-3', 'tempo': 0},
                            {'id': 'unrequested', 'tempo': 88},
                          ],
                          'has_more': true,
                          'next_page': 2,
                        }
                      : {
                          'tracks': [
                            {'id': 'track-4', 'tempo': 'not-a-number'},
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
        'track-1',
        'track-2',
        'track-3',
        'track-4',
      ]);

      expect(result, {'track-1': 144, 'track-2': 101});
      expect(requests, hasLength(3));
      expect(requests.first.method, 'POST');
      expect(requests.first.data, {
        'user': 'test-user',
        'password': 'test-password',
      });
      expect(requests.first.headers['X-Requested-With'], 'XMLHttpRequest');
      for (final request in requests.skip(1)) {
        expect(request.headers['Cookie'], 'API_TOKEN=jwt-value');
        expect(request.queryParameters['include_embeddings'], 'false');
        expect(
          request.queryParameters['ids'],
          'track-1,track-2,track-3,track-4',
        );
      }
      expect(requests.map((request) => request.queryParameters['page']), [
        null,
        1,
        2,
      ]);
    },
  );

  test('limits each request to the documented 500 item IDs', () async {
    final idCounts = <int>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final ids = options.queryParameters['ids'];
            if (ids is String) idCounts.add(ids.split(',').length);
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
      List.generate(501, (index) => 'item-$index'),
    );

    expect(idCounts, [500, 1]);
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
