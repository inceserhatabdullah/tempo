import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/models/app_settings.dart';
import 'package:tempo/providers/settings_providers.dart';

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsPreferencesProvider).load();

  Future<void> setLocaleCode(String? localeCode) async {
    state = AppSettings(
      localeCode: localeCode,
      themeMode: state.themeMode,
      notificationsEnabled: state.notificationsEnabled,
    );

    await ref.read(settingsPreferencesProvider).saveLocaleCode(localeCode);
  }

  Future<void> setThemeMode(AppThemeMode themeMode) async {
    state = AppSettings(
      localeCode: state.localeCode,
      themeMode: themeMode,
      notificationsEnabled: state.notificationsEnabled,
    );
  }
}
