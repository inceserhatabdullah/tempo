import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/daily_reward.dart';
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

  static int calculateCurrentStreak({
    required Iterable<DailyReward> rewards,
    required DateTime today,
  }) {
    final rewardMap = {for (final reward in rewards) reward.dateKey: reward};

    var cursor = DateTime(today.year, today.month, today.day);
    var streak = 0;

    final todayReward = rewardMap[dateKeyof(cursor)];

    if (todayReward == null ||
        todayReward.plannedCount == 0 ||
        !todayReward.isCompleted) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    while (true) {
      final reward = rewardMap[dateKeyof(cursor)];

      if (reward == null || reward.plannedCount == 0 || !reward.isCompleted) {
        break;
      }

      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }
}