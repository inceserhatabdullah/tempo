import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';

typedef Streak = ({int current, int longest});

abstract final class StreakCalculator {
  static Streak calculate({
    required Habit habit,
    required Iterable<HabitLog> logs,
    required DateTime today,
  }) {
    final done = {
      for (final log in logs)
        if (log.habitId == habit.id) log.dateKey,
    };

    if (done.isEmpty) return (current: 0, longest: 0);

    var day = DateTime.parse(done.reduce((a, b) => a.compareTo(b) < 0 ? a : b));
    final end = DateTime(today.year, today.month, today.day);
    final todayKey = dateKeyof(today);

    var current = 0;
    var longest = 0;

    while (!day.isAfter(end)) {
      if (habit.isActiveOn(day)) {
        final key = dateKeyof(day);

        if (done.contains(key)) {
          current++;

          if (current > longest) longest = current;
        } else if (key != todayKey) {
          current = 0; // missed day
        }
      }

      day = DateTime(day.year, day.month, day.day + 1);
    }
    return (current: current, longest: longest);
  }
}
