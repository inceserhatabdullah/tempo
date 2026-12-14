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
  String get addHabitTitle => 'Yeni alışkanlık';

  @override
  String get habitNameLabel => 'Alışkanlık adı';

  @override
  String get saveButton => 'Kaydet';

  @override
  String get habitLimitMessage => 'En fazla 3 alışkanlık takip edebilirsin';

  @override
  String get templateReadBook => 'Kitap oku';

  @override
  String get templateDrinkWater => 'Su iç';

  @override
  String get templateExercise => 'Egzersiz yap';

  @override
  String get templateWalk => 'Yürüyüş yap';

  @override
  String get templateMeditate => 'Meditasyon yap';

  @override
  String get templateSleepEarly => 'Erken uyu';

  @override
  String get templateStudyLanguage => 'Dil çalış';

  @override
  String get templateJournal => 'Günlük yaz';

  @override
  String get templateWakeUpEarly => 'Erken kalk';

  @override
  String get templateLimitScreenTime => 'Ekran süresini sınırla';

  @override
  String get templateBalancedNutrition => 'Dengeli beslen';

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
