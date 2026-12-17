import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tempo/enums/app_theme_mode.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/screens/main_screen.dart';
import 'package:tempo/services/settings_preferences.dart';

import 'theme/app_theme.dart';
import 'l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  // Required before using plugins ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        settingsPreferencesProvider.overrideWithValue(
          SettingsPreferences(preferences),
        ),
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

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // if the system language is Turkish appy `tr` otherwise default language ise `en`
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
