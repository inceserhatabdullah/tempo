import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/constants/app_constants.dart';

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

/// Whether another active habit can still be added (free plan limit).
final canAddHabitProvider = Provider<bool>((ref) {
  final activeCount = ref.watch(activeHabitsProvider).value?.length ?? 0;
  return activeCount < appConstant.maxActiveHabits;
});

final allHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllHabits(),
);
