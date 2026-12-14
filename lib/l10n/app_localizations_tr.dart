// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get homeTitle => 'Bugün';

  @override
  String get homeEmptyMessage => 'Bugün için alışkanlık yok';

  @override
  String habitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seri',
      zero: 'Henüz seri yok',
    );
    return '$_temp0';
  }
}
