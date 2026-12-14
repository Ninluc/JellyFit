import 'package:flutter/material.dart';

import '../widgets/demo_notice.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.onDemoControlTap, super.key});

  final VoidCallback onDemoControlTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      key: const ValueKey('settings-screen'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const DemoNotice(
          label: 'EXAMPLE SETTINGS',
          message: 'not saved · not connected',
        ),
        const SizedBox(height: 22),
        Text(
          'Jellyfin',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        const _SampleSettingField(
          label: 'Jellyfin server',
          value: 'https://jellyfin.example',
        ),
        const SizedBox(height: 14),
        const _SampleSettingField(
          label: 'API key',
          value: 'EXAMPLE-KEY-NOT-CONFIGURED',
        ),
        const SizedBox(height: 14),
        const _SampleSettingField(label: 'User ID', value: 'demo-user-id'),
        const SizedBox(height: 14),
        const _SampleSettingField(
          label: 'Music library',
          value: 'Example Music',
        ),
        const SizedBox(height: 26),
        Text(
          'Offline cache',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        const _SampleSettingField(
          label: 'Cache location',
          value: 'App storage (example)',
        ),
        const SizedBox(height: 14),
        const _SampleSettingField(
          label: 'Maximum cached tracks',
          value: '500 tracks (example)',
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Wi-Fi only sync'),
            subtitle: const Text('Example preference · not saved'),
            value: true,
            onChanged: (_) => onDemoControlTap(),
            secondary: const Icon(Icons.wifi_rounded),
          ),
        ),
      ],
    );
  }
}

class _SampleSettingField extends StatelessWidget {
  const _SampleSettingField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: value,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(value),
        ),
      ),
    );
  }
}
