import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _systemLocale = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final titleStyle = theme.textTheme.titleMedium;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.sm,
                top: AppSpacing.sm,
              ),
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                Text(localizations.languageLabel, style: titleStyle),
                const SizedBox(height: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.xl),
                Text(localizations.themeLabel, style: titleStyle),
                const SizedBox(height: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile(
                  value: settings.notificationsEnabled,
                  onChanged: (isEnabled) async {
                    final messenger = ScaffoldMessenger.of(context);

                    final isSaved = await notifier.setNotificationsEnabled(
                      isEnabled,
                    );

                    if (!context.mounted || isSaved) return;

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
