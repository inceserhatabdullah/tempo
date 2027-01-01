import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_dashboard.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/services/streak_calculator.dart';

enum HabitDashboardPeriod { week, month, year }

abstract final class HabitDashboardCalculator {
  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static DateTime _resolveEndDate({
    required DateTime? archivedDate,
    required DateTime today,
  }) {
    if (archivedDate != null && !archivedDate.isAfter(today)) {
      return _addDays(archivedDate, -1);
    }
    return today;
  }

  static HabitDashboard calculate({
    required Habit habit,
    required List<HabitLog> logs,
    required DateTime today,
    required int month,
    required int year,
    int historyDays = 90,
  }) {
    final normalizedToday = _dateOnly(today);
    final createdDate = _dateOnly(habit.createdAt);
    final archivedDate = habit.archivedAt == null
        ? null
        : _dateOnly(habit.archivedAt!);

    final endDate = _resolveEndDate(
      archivedDate: archivedDate,
      today: normalizedToday,
    );

    final completed = <String>{
      for (final log in logs)
        if (log.habitId == habit.id) log.dateKey,
    };

    final scheduledKeys = <String>{};
    final monthScheduledKeys = <String>{};

    for (
      var date = createdDate;
      !date.isAfter(endDate);
      date = _addDays(date, 1)
    ) {
      if (!habit.isActiveOn(date)) continue;

      final key = dateKeyof(date);
      scheduledKeys.add(key);

      if (date.year == year && date.month == month) {
        monthScheduledKeys.add(key);
      }
    }

    final completedScheduled = completed.where(scheduledKeys.contains).toSet();

    final todayKey = dateKeyof(normalizedToday);
    final todayPending =
        scheduledKeys.contains(todayKey) &&
        !completedScheduled.contains(todayKey);
    final dueCount = scheduledKeys.length - (todayPending ? 1 : 0);

    final completionRate = dueCount == 0
        ? null
        : completedScheduled.length / dueCount;

    final streaks = StreakCalculator.calculate(
      habit: habit,
      logs: logs,
      today: normalizedToday,
    );

    final weekStart = _addDays(normalizedToday, -(normalizedToday.weekday - 1));
    final lastWeekStart = _addDays(weekStart, -7);

    final thisWeek = <String>{};
    final lastWeek = <String>{};

    for (var i = 0; i < 7; i++) {
      final currentKey = dateKeyof(_addDays(weekStart, i));
      final previousKey = dateKeyof(_addDays(lastWeekStart, i));

      if (completedScheduled.contains(currentKey)) {
        thisWeek.add(currentKey);
      }

      if (completedScheduled.contains(previousKey)) {
        lastWeek.add(previousKey);
      }
    }

    final monthCompletions = completedScheduled
        .where(monthScheduledKeys.contains)
        .toSet();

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
      completedDateKeys: completedScheduled,
    );
  }

  static double? calculatePeriodRate({
    required Habit habit,
    required HabitDashboard dashboard,
    required HabitDashboardPeriod period,
    required DateTime today,
    required int month,
    required int year,
  }) {
    final normalizedToday = _dateOnly(today);
    final createdDate = _dateOnly(habit.createdAt);

    final archivedDate = habit.archivedAt == null
        ? null
        : _dateOnly(habit.archivedAt!);

    final endDate = _resolveEndDate(
      archivedDate: archivedDate,
      today: normalizedToday,
    );

    late DateTime periodStart;
    late DateTime periodEnd;

    switch (period) {
      case HabitDashboardPeriod.week:
        periodStart = _addDays(normalizedToday, -(normalizedToday.weekday - 1));
        periodEnd = _addDays(periodStart, 6);

      case HabitDashboardPeriod.month:
        periodStart = DateTime(year, month, 1);
        periodEnd = DateTime(year, month + 1, 0);

      case HabitDashboardPeriod.year:
        periodStart = DateTime(year, 1, 1);
        periodEnd = DateTime(year, 12, 31);
    }

    final start = createdDate.isAfter(periodStart) ? createdDate : periodStart;
    final end = endDate.isBefore(periodEnd) ? endDate : periodEnd;

    var plannedCount = 0;
    var completedCount = 0;

    for (var date = start; !date.isAfter(end); date = _addDays(date, 1)) {
      if (!habit.isActiveOn(date)) continue;

      final isCompleted = dashboard.completedDateKeys.contains(dateKeyof(date));
      final isToday = dateKeyof(date) == dateKeyof(normalizedToday);
      if (isToday && !isCompleted) continue;

      plannedCount++;
      if (isCompleted) completedCount++;
    }

    if (plannedCount == 0) return null;

    return completedCount / plannedCount;
  }

  static List<DailyStreakPoint> _calculateHistory({
    required Habit habit,
    required Set<String> completed,
    required DateTime today,
    required int days,
  }) {
    if (days <= 0) return [];

    final normalizedToday = _dateOnly(today);
    final createdDate = _dateOnly(habit.createdAt);
    final archivedDate = habit.archivedAt == null
        ? null
        : _dateOnly(habit.archivedAt!);

    final endDate = _resolveEndDate(
      archivedDate: archivedDate,
      today: normalizedToday,
    );

    if (createdDate.isAfter(endDate)) return [];

    final historyStart = _addDays(normalizedToday, -(days - 1));

    final result = <DailyStreakPoint>[];
    var streak = 0;

    for (
      var date = createdDate;
      !date.isAfter(endDate);
      date = _addDays(date, 1)
    ) {
      if (habit.isActiveOn(date)) {
        final key = dateKeyof(date);
        final isCompleted = completed.contains(key);

        if (date != normalizedToday || isCompleted) {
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
