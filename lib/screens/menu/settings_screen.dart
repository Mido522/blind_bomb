import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionLabel('Audio'),
          ListTile(
            title: const Text('Music volume'),
            subtitle: Slider(
              value: settings.musicVolume,
              onChanged: notifier.setMusicVolume,
            ),
          ),
          ListTile(
            title: const Text('Sound effects volume'),
            subtitle: Slider(
              value: settings.soundVolume,
              onChanged: notifier.setSoundVolume,
            ),
          ),
          const Divider(height: 32),
          _SectionLabel('Feedback'),
          SwitchListTile(
            title: const Text('Vibration'),
            value: settings.vibrationEnabled,
            onChanged: notifier.setVibrationEnabled,
          ),
          const Divider(height: 32),
          _SectionLabel('Appearance'),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: notifier.setDarkMode,
          ),
          const Divider(height: 32),
          _SectionLabel('Language'),
          RadioListTile<String>(
            title: const Text('English'),
            value: 'en',
            groupValue: settings.languageCode,
            onChanged: (v) => notifier.setLanguageCode(v!),
          ),
          RadioListTile<String>(
            title: const Text('العربية (Arabic)'),
            value: 'ar',
            groupValue: settings.languageCode,
            onChanged: (v) => notifier.setLanguageCode(v!),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
