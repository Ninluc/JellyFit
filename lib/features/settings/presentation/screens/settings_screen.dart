import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      key: const ValueKey('settings-screen'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Text(
          localizations.jellyfin,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        _SettingField(
          label: localizations.jellyfinServer,
          guidance: localizations.serverUrlGuidance,
        ),
        const SizedBox(height: 16),
        _SettingField(
          label: localizations.apiKey,
          guidance: localizations.apiKeyGuidance,
        ),
        const SizedBox(height: 16),
        _SettingField(
          label: localizations.userId,
          guidance: localizations.userIdGuidance,
        ),
        const SizedBox(height: 16),
        _SettingField(
          label: localizations.musicLibrary,
          guidance: localizations.musicLibraryGuidance,
        ),
        const SizedBox(height: 28),
        Text(
          localizations.offlineCache,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        _SettingField(
          label: localizations.cacheLocation,
          guidance: localizations.cacheLocationGuidance,
        ),
        const SizedBox(height: 16),
        _SettingField(
          label: localizations.maximumCachedTracks,
          guidance: localizations.maximumCachedTracksGuidance,
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: Text(localizations.wifiOnlySync),
            subtitle: Text(localizations.wifiOnlySyncGuidance),
            value: true,
            onChanged: (_) {},
            secondary: const Icon(Icons.wifi_rounded),
          ),
        ),
      ],
    );
  }
}

class _SettingField extends StatelessWidget {
  const _SettingField({required this.label, required this.guidance});

  final String label;
  final String guidance;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          readOnly: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: label,
            helperText: guidance,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
