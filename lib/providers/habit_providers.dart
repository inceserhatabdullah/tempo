import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/daily_reward.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/providers/database_providers.dart';

/// Active (non-archived) habits, oldest first. Emits on every database change.
final activeHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchActiveHabits(),
);

/// Completion logs of a single day, keyed by `YYYY-MM-DD`.
final habitLogsForDateProvider = StreamProvider.family<List<HabitLog>, String>(
  (ref, dateKey) =>
      ref.watch(habitRepositoryProvider).watchLogsForDate(dateKey),
);

/// All completion logs of a single habit. Used for streak calculation and for
/// deriving "completed today" without an extra query.
final habitLogsForHabitProvider = StreamProvider.family<List<HabitLog>, String>(
  (ref, habitId) =>
      ref.watch(habitRepositoryProvider).watchLogsForHabit(habitId),
);

final allHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllHabits(),
);

final dailyRewardsProvider = StreamProvider<List<DailyReward>>(
  (ref) => ref.watch(dailyRewardRepositoryProvider).watchAllRewards(),
);

final dailyRewardForDateProvider = StreamProvider.family<DailyReward?, String>(
  (ref, dateKey) =>
      ref.watch(dailyRewardRepositoryProvider).watchRewardForDate(dateKey),
);
