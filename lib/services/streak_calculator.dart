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
    final normalizedToday = DateTime(today.year, today.month, today.day);

    final createdDate = DateTime(
      habit.createdAt.year,
      habit.createdAt.month,
      habit.createdAt.day,
    );

    final archivedDate = habit.archivedAt == null
        ? null
        : DateTime(
            habit.archivedAt!.year,
            habit.archivedAt!.month,
            habit.archivedAt!.day,
          );

    // Arşivleme günü dahil edilmez.
    final endDate =
        archivedDate != null && !archivedDate.isAfter(normalizedToday)
        ? archivedDate.subtract(const Duration(days: 1))
        : normalizedToday;

    final completed = {
      for (final log in logs)
        if (log.habitId == habit.id) log.dateKey,
    };

    var current = 0;
    var longest = 0;

    if (createdDate.isAfter(endDate)) {
      return (current: 0, longest: 0);
    }

    for (
      var date = createdDate;
      !date.isAfter(endDate);
      date = date.add(const Duration(days: 1))
    ) {
      if (!habit.isActiveOn(date)) continue;

      final key = dateKeyof(date);

      if (completed.contains(key)) {
        current++;

        if (current > longest) {
          longest = current;
        }
      } else if (date != normalizedToday) {
        current = 0;
      }
    }

    return (current: current, longest: longest);
  }
}
