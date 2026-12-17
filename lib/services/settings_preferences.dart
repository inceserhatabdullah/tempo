import 'package:shared_preferences/shared_preferences.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/models/app_settings.dart';

class SettingsPreferences {
  const SettingsPreferences(this._preferences);

  static const _localeCodeKey = 'locale_code';
  static const _themeModeKey = 'theme_mode';
  static const _notificationsEnabledKey = 'notifications_enabled';

  final SharedPreferences _preferences;

  AppSettings load() {
    return AppSettings(
      localeCode: _preferences.getString(_localeCodeKey),
      themeMode:
          AppThemeMode.values.asNameMap()[_preferences.getString(
            _themeModeKey,
          )] ??
          AppThemeMode.system,
      notificationsEnabled:
          _preferences.getBool(_notificationsEnabledKey) ?? true,
    );
  }

  Future<void> saveLocaleCode(String? localeCode) async {
    localeCode == null
        ? await _preferences.remove(_localeCodeKey)
        : await _preferences.setString(_localeCodeKey, localeCode);
  }

  Future<void> saveThemeMode(AppThemeMode themeMode) async {
    await _preferences.setString(_themeModeKey, themeMode.name);
  }

  Future<void> saveNotificationsEnabled(bool isEnabled) async {
    await _preferences.setBool(_notificationsEnabledKey, isEnabled);
  }
}
