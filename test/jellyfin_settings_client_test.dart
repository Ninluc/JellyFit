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
}
