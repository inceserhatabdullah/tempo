import 'package:flutter/foundation.dart';

@immutable
class HabitDashboard {
  const HabitDashboard({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletedDays,
    required this.completionRate,
    required this.thisWeekCompletions,
    required this.lastWeekCompletions,
    required this.monthCompletions,
    required this.streakHistory,
    required this.nextMilestone,
    required this.completedDateKeys,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalCompletedDays;
  final double? completionRate;

  final Set<String> thisWeekCompletions;
  final Set<String> lastWeekCompletions;
  final Set<String> monthCompletions;

  /// Daily streak values, oldest first.
  final List<DailyStreakPoint> streakHistory;

  final int? nextMilestone;
  final Set<String> completedDateKeys;
}

@immutable
class DailyStreakPoint {
  const DailyStreakPoint({required this.date, required this.streak});

  final DateTime date;
  final int streak;
}
