import 'package:tempo/enums/habit_template.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';

extension HabitTemplateTitle on AppLocalizations {
  String templateTitle(HabitTemplate template) => switch (template) {
    HabitTemplate.readBook => templateReadBook,
    HabitTemplate.drinkWater => templateDrinkWater,
    HabitTemplate.exercise => templateExercise,
    HabitTemplate.walk => templateWalk,
    HabitTemplate.meditate => templateMeditate,
    HabitTemplate.sleepEarly => templateSleepEarly,
    HabitTemplate.foreignLanguage => templateforeignLanguage,
    HabitTemplate.journal => templateJournal,
    HabitTemplate.wakeUpEarly => templateWakeUpEarly,
    HabitTemplate.limitScreenTime => templateLimitScreenTime,
    HabitTemplate.balancedNutrition => templateBalancedNutrition,
  };

  String habitTitle(Habit habit) {
    final key = habit.templateKey;
    return key == null
        ? habit.title
        : templateTitle(HabitTemplate.values.byName(key));
  }
}
