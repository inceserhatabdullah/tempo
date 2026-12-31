import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/models/app_settings.dart';
import 'package:tempo/providers/notification_providers.dart';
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

    await ref.read(settingsPreferencesProvider).saveThemeMode(themeMode);
  }

  /// Returns false if notifications could not be enabled
  /// because the user denied the permission.
  Future<bool> setNotificationsEnabled(bool isEnabled) async {
    if (isEnabled) {
      final isGranted = await ref
          .read(notificationServiceProvider)
          .requestPermission();
      if (!isGranted) return false;
    }

    state = AppSettings(
      localeCode: state.localeCode,
      themeMode: state.themeMode,
      notificationsEnabled: isEnabled,
    );

    await ref
        .read(settingsPreferencesProvider)
        .saveNotificationsEnabled(isEnabled);

    return true;
  }
}
