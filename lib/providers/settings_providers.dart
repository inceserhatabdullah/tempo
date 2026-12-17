import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/app_settings.dart';
import 'package:tempo/notifiers/settings_notifier.dart';
import 'package:tempo/services/notification_service.dart';
import 'package:tempo/services/settings_preferences.dart';

final settingsPreferencesProvider = Provider<SettingsPreferences>(
  (ref) => throw UnimplementedError('settingsPreferencesProvider'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Overridden in main() with an initialized service.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError('notificationServiceProvider'),
);
