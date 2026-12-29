import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _systemLocale = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Sol üst kapatma ikonu
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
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

                const SizedBox(height: 16),

                SwitchListTile(
                  value: settings.notificationsEnabled,
                  onChanged: (isEnabled) async {
                    final messenger = ScaffoldMessenger.of(context);

                    final isSaved = await notifier.setNotificationsEnabled(
                      isEnabled,
                    );

                    if (isSaved) return;

                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            localizations.notificationsPermissionDenied,
                          ),
                        ),
                      );
                  },
                  subtitle: Text(localizations.notificationsDescription),
                  title: Text(localizations.notificationsLabel),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
