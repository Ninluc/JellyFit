import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/features/cache/domain/bpm_metadata.dart';
import 'package:jellyfit/features/settings/data/audiomuse_settings_client.dart';
import 'package:jellyfit/features/settings/data/jellyfin_settings_client.dart';
import 'package:jellyfit/features/settings/domain/jellyfin_settings.dart';

const _liveConfigPath = '.secrets/jellyfit-live-test.json';

void main() {
  final configFile = File(_liveConfigPath);
  test(
    'read-only Jellyfin and AudioMuse live metadata smoke test',
    () async {
      try {
        final decoded = jsonDecode(await configFile.readAsString());
        if (decoded is! Map<String, dynamic>) {
          fail('Live-test configuration is invalid.');
        }
        final jellyfinConfig = decoded['jellyfin'];
        final audioMuseConfig = decoded['audiomuse'];
        final trackIds = decoded['track_ids'];
        if (jellyfinConfig is! Map<String, dynamic> ||
            audioMuseConfig is! Map<String, dynamic> ||
            trackIds is! List ||
            trackIds.isEmpty ||
            trackIds.any((id) => id is! String || id.trim().isEmpty)) {
          fail('Live-test configuration is incomplete.');
        }

        final jellyfinSettings = JellyfinSettings(
          serverUrl: _requiredString(jellyfinConfig, 'server_url'),
          apiKey: _requiredString(jellyfinConfig, 'api_key'),
          userId: _requiredString(jellyfinConfig, 'user_id'),
          musicLibraryId: _requiredString(jellyfinConfig, 'music_library_id'),
        );
        final audioMuseSettings = AudioMuseSettings(
          serverUrl: _requiredString(audioMuseConfig, 'server_url'),
          username: _requiredString(audioMuseConfig, 'username'),
          password: _requiredString(audioMuseConfig, 'password'),
        );
        final ids = trackIds.cast<String>();

        final jellyfinTracks = await JellyfinSettingsClient(
          dio: Dio(),
        ).getMusicTracks(jellyfinSettings, itemIds: ids);
        final audioMuseBpms = await AudioMuseSettingsClient(
          dio: Dio(),
        ).getBpms(audioMuseSettings, ids);
        final jellyfinById = {
          for (final song in jellyfinTracks) song.itemId: song,
        };
        expect(jellyfinById.keys.toSet(), containsAll(ids));

        final resolvedBpms = <String, int>{};
        for (final id in ids) {
          final bpm = resolveTrackBpm(
            jellyfinBpm: jellyfinById[id]?.bpm,
            audioMuseBpm: audioMuseBpms[id],
          );
          if (bpm != null) resolvedBpms[id] = bpm;
          if (jellyfinById[id]?.bpm != null && audioMuseBpms.containsKey(id)) {
            expect(bpm, jellyfinById[id]!.bpm);
          }
        }
        expect(resolvedBpms, isNotEmpty);
      } catch (_) {
        fail(
          'Live metadata smoke test failed. Details are suppressed to protect '
          'credentials; check the local secret config and service availability.',
        );
      }
    },
    skip: configFile.existsSync()
        ? null
        : 'Create the ignored local live-test config to enable this test.',
  );
}

String _requiredString(Map<String, dynamic> values, String key) {
  final value = values[key];
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Live-test configuration is incomplete.');
  }
  return value.trim();
}
