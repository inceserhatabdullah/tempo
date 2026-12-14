// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get homeTitle => 'Today';

  @override
  String get homeEmptyMessage => 'No habits for today';

  @override
  String get addHabitTitle => 'New habit';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get saveButton => 'Save';

  @override
  String get habitLimitMessage => 'You can track up to 3 habits';

  @override
  String get templateReadBook => 'Read a book';

  @override
  String get templateDrinkWater => 'Drink water';

  @override
  String get templateExercise => 'Exercise';

  @override
  String get templateWalk => 'Take a walk';

  @override
  String get templateMeditate => 'Meditate';

  @override
  String get templateSleepEarly => 'Sleep early';

  @override
  String get templateStudyLanguage => 'Study a language';

  @override
  String get templateJournal => 'Write a journal';

  @override
  String get templateWakeUpEarly => 'Wake up early';

  @override
  String get templateLimitScreenTime => 'Limit screen time';

  @override
  String get templateBalancedNutrition => 'Eat a balanced diet';

  @override
  String habitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }
}
