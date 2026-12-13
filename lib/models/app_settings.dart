import 'package:tempo/enums/app_theme_mode.dart';

class AppSettings {
  const AppSettings({
    this.localeCode,
    this.themeMode = AppThemeMode.system,
    this.notificationsEnabled = true,
  });

  final String? localeCode; // null = system
  final AppThemeMode themeMode;
  final bool notificationsEnabled;
}
