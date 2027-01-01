import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_template.dart';

extension HabitTemplateIcon on HabitTemplate {
  IconData get icon => switch (this) {
    HabitTemplate.readBook => Icons.menu_book_rounded,
    HabitTemplate.drinkWater => Icons.water_drop_rounded,
    HabitTemplate.exercise => Icons.fitness_center_rounded,
    HabitTemplate.walk => Icons.directions_walk_rounded,
    HabitTemplate.meditate => Icons.self_improvement_rounded,
    HabitTemplate.sleepEarly => Icons.bedtime_rounded,
    HabitTemplate.foreignLanguage => Icons.translate_rounded,
    HabitTemplate.balancedNutrition => Icons.restaurant_rounded,
    HabitTemplate.wakeUpEarly => Icons.wb_sunny_rounded,
    HabitTemplate.limitScreenTime => Icons.phonelink_erase_rounded,
    HabitTemplate.journal => Icons.edit_note_rounded,
  };
}
