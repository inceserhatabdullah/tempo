import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/daily_reward_result.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';

abstract final class DailyRewardCalculator {
  static DailyRewardResult calculate({
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required DateTime date,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);

    final scheduledHabits = habits.where((habit) {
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

      final wasCreated = !createdDate.isAfter(normalizedDate);

      // Arşivleme günü dahil edilmez.
      final wasNotArchived =
          archivedDate == null || normalizedDate.isBefore(archivedDate);

      return wasCreated && wasNotArchived && habit.isActiveOn(normalizedDate);
    }).toList();

    final plannedCount = scheduledHabits.length;

    if (plannedCount == 0) {
      return const DailyRewardResult(plannedCount: 0, completedCount: 0);
    }

    final scheduledHabitIds = {for (final habit in scheduledHabits) habit.id};

    final todayKey = dateKeyof(normalizedDate);

    final completedHabitIds = {
      for (final log in logs)
        if (log.dateKey == todayKey && scheduledHabitIds.contains(log.habitId))
          log.habitId,
    };

    return DailyRewardResult(
      plannedCount: plannedCount,
      completedCount: completedHabitIds.length,
    );
  }
}
