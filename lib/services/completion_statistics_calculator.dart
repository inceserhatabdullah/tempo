import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';

/// Completion summary of a single calendar day.
class DailyCompletion {
  const DailyCompletion({
    required this.date,
    required this.scheduledCount,
    required this.completedCount,
  });

  final DateTime date;
  final int scheduledCount;
  final int completedCount;
}

abstract final class CompletionStatisticsCalculator {
  /// Returns one entry per day, oldest first, ending with [today].
  static List<DailyCompletion> dailyCompletions({
    required List<Habit> habits,
    required List<HabitLog> logs,
    required DateTime today,
    required int dayCount,
  }) {
    // A record set gives constant-time lookup by habit and day.
    final completedEntries = {
      for (final log in logs) (log.habitId, log.dateKey),
    };

    return List.generate(dayCount, (index) {
      final date = DateTime(
        today.year,
        today.month,
        today.day - (dayCount - 1 - index),
      );
      final dateKey = dateKeyof(date);

      final scheduledHabits = habits.where((habit) {
        final archivedAt = habit.archivedAt;
        return habit.isActiveOn(date) &&
            dateKeyof(habit.createdAt).compareTo(dateKey) <= 0 &&
            (archivedAt == null ||
                dateKeyof(archivedAt).compareTo(dateKey) > 0);
      }).toList();

      return DailyCompletion(
        date: date,
        scheduledCount: scheduledHabits.length,
        completedCount: scheduledHabits
            .where((habit) => completedEntries.contains((habit.id, dateKey)))
            .length,
      );
    });
  }

  /// Ratio between 0 and 1, or null when nothing was scheduled.
  static double? completionRate(List<DailyCompletion> days) {
    var scheduled = 0;
    var completed = 0;
    for (final day in days) {
      scheduled += day.scheduledCount;
      completed += day.completedCount;
    }

    return scheduled == 0 ? null : completed / scheduled;
  }
}
