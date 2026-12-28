import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/providers/daily_reward_providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/reminder_providers.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/screens/main_screen.dart';
import 'package:tempo/services/settings_preferences.dart';

import 'theme/app_theme.dart';
import 'l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/services/notification_service.dart';

Future<void> main() async {
  // Required before using plugins ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        settingsPreferencesProvider.overrideWithValue(
          SettingsPreferences(preferences),
        ),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const TempoApp(),
    ),
  );
}

class TempoApp extends ConsumerWidget {
  const TempoApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final localeCode = settings.localeCode;

    // Keeps scheduled reminders in sync while the app is running.
    ref.watch(habitReminderSyncProvider);
    ref.watch(planReminderSyncProvider);
    // Creates missing historical daily reward records.
    ref.listen(historicalDailyRewardSyncProvider, (_, next) {
      if (next.hasError) {
        debugPrint(
          'Historical daily reward sync failed: '
          '${next.error}\n${next.stackTrace}',
        );
      }
    });

    // Cleans expired notifications once per app session.
    ref.listen(expiredNotificationCleanupProvider, (_, next) {
      if (next.hasError) {
        debugPrint(
          'Notification cleanup failed: ${next.error}\n${next.stackTrace}',
        );
      }
    });

    ref.listen(dueNotificationSyncProvider, (_, next) {
      if (next.hasError) {
        debugPrint(
          'Due notification sync failed: ${next.error}\n${next.stackTrace}',
        );
      }
    });

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Use `tr` if the system language is Turkish, otherwise fall back to `en`.
      localeListResolutionCallback: (locales, supportedLocales) =>
          locales?.firstOrNull?.languageCode == 'tr'
          ? const Locale('tr')
          : const Locale('en'),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: localeCode == null ? null : Locale(localeCode),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      home: const MainScreen(),
    );
  }
}
