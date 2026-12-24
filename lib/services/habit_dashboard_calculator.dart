import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit_dashboard.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/services/streak_calculator.dart';

abstract final class HabitDashboardCalculator {
  static HabitDashboard calculate({
    required Habit habit,
    required List<HabitLog> logs,
    required DateTime today,
    required int month,
    required int year,
    int historyDays = 90,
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
        archivedDate != null &&
            archivedDate.isBefore(normalizedToday.add(const Duration(days: 1)))
        ? archivedDate.subtract(const Duration(days: 1))
        : normalizedToday;

    final completed = {
      for (final log in logs)
        if (log.habitId == habit.id) log.dateKey,
    };

    // Alışkanlığın gerçekten planlandığı günler.
    final scheduledDates = <DateTime>[];
    final scheduledKeys = <String>{};

    if (!createdDate.isAfter(endDate)) {
      for (
        var date = createdDate;
        !date.isAfter(endDate);
        date = date.add(const Duration(days: 1))
      ) {
        if (habit.isActiveOn(date)) {
          scheduledDates.add(date);
          scheduledKeys.add(dateKeyof(date));
        }
      }
    }

    // Yalnızca planlanmış günlerdeki tamamlamalar geçerlidir.
    final completedScheduled = completed.where(scheduledKeys.contains).toSet();

    final completionRate = scheduledKeys.isEmpty
        ? null
        : completedScheduled.length / scheduledKeys.length;

    final streaks = StreakCalculator.calculate(
      habit: habit,
      logs: logs,
      today: normalizedToday,
    );

    // Haftalık istatistikler.
    final weekStart = normalizedToday.subtract(
      Duration(days: normalizedToday.weekday - 1),
    );

    final thisWeek = <String>{};
    final lastWeek = <String>{};

    for (var i = 0; i < 7; i++) {
      final currentDate = weekStart.add(Duration(days: i));
      final previousDate = currentDate.subtract(const Duration(days: 7));

      final currentKey = dateKeyof(currentDate);
      final previousKey = dateKeyof(previousDate);

      if (completedScheduled.contains(currentKey)) {
        thisWeek.add(currentKey);
      }

      if (completedScheduled.contains(previousKey)) {
        lastWeek.add(previousKey);
      }
    }

    // Aylık tamamlanmalar.
    final monthCompletions = <String>{};

    for (final key in completedScheduled) {
      final date = DateTime.parse(key);

      if (date.year == year && date.month == month) {
        monthCompletions.add(key);
      }
    }

    final history = _calculateHistory(
      habit: habit,
      completed: completedScheduled,
      today: normalizedToday,
      days: historyDays,
    );

    return HabitDashboard(
      currentStreak: streaks.current,
      longestStreak: streaks.longest,
      totalCompletedDays: completedScheduled.length,
      completionRate: completionRate,
      thisWeekCompletions: thisWeek,
      lastWeekCompletions: lastWeek,
      monthCompletions: monthCompletions,
      streakHistory: history,
      nextMilestone: _nextMilestone(streaks.current),
    );
  }

  static List<DailyStreakPoint> _calculateHistory({
    required Habit habit,
    required Set<String> completed,
    required DateTime today,
    required int days,
  }) {
    if (days <= 0) return [];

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
    final endDate = archivedDate != null && !archivedDate.isAfter(today)
        ? archivedDate.subtract(const Duration(days: 1))
        : today;

    if (createdDate.isAfter(endDate)) return [];

    final historyStart = today.subtract(Duration(days: days - 1));

    final result = <DailyStreakPoint>[];
    var streak = 0;

    for (
      var date = createdDate;
      !date.isAfter(endDate);
      date = date.add(const Duration(days: 1))
    ) {
      if (habit.isActiveOn(date)) {
        final key = dateKeyof(date);
        final isCompleted = completed.contains(key);

        // Bugün henüz tamamlanmadıysa mevcut seri korunur.
        if (date != today || isCompleted) {
          if (isCompleted) {
            streak++;
          } else {
            streak = 0;
          }
        }
      }

      if (!date.isBefore(historyStart)) {
        result.add(DailyStreakPoint(date: date, streak: streak));
      }
    }

    return result;
  }

  static int? _nextMilestone(int current) {
    for (final milestone in [7, 14, 21]) {
      if (current < milestone) return milestone;
    }

    return null;
  }
}
