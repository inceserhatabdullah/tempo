import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Segment values cannot rely on null, so "system" has its own marker.
  static const _systemLocale = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(localizations.languageLabel, style: titleStyle),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: _systemLocale,
                label: Text(localizations.systemOption),
              ),
              ButtonSegment(
                value: 'tr',
                label: Text(localizations.turkishLanguageName),
              ),
              ButtonSegment(
                value: 'en',
                label: Text(localizations.englishLanguageName),
              ),
            ],
            selected: {settings.localeCode ?? _systemLocale},
            onSelectionChanged: (selection) => notifier.setLocaleCode(
              selection.first == _systemLocale ? null : selection.first,
            ),
          ),
          const SizedBox(height: 24),
          Text(localizations.themeLabel, style: titleStyle),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text(localizations.systemOption),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                label: Text(localizations.lightThemeOption),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                label: Text(localizations.darkThemeOption),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) =>
                notifier.setThemeMode(selection.first),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: settings.notificationsEnabled,
            onChanged: (isEnabled) async {
              final messenger = ScaffoldMessenger.of(context);

              final isSaved = await notifier.setNotificationsEnabled(isEnabled);
              if (isSaved) return;

              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(localizations.notificationsPermissionDenied),
                  ),
                );
            },
            subtitle: Text(localizations.notificationsDescription),
            title: Text(localizations.notificationsLabel),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
