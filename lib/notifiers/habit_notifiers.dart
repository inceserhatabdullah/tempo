import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

typedef DeletedHabit = ({Habit habit, List<HabitLog> logs});

final habitProviderNotifier = NotifierProvider<HabitNotifier, void>(
  HabitNotifier.new,
);

class HabitNotifier extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<bool> addHabit({
    required String title,
    required List<int> targetDays,
    String? templateKey,
    int reminderMinutes = 21 * 60,
  }) async {
    final activeHabits = await ref.read(activeHabitsProvider.future);

    if (templateKey != null &&
        activeHabits.any((habit) => habit.templateKey == templateKey)) {
      return false;
    }

    final now = DateTime.now();
    final habit = Habit(
      id: _uuid.v4(),
      title: title,
      templateKey: templateKey,
      targetDays: List.unmodifiable(targetDays),
      reminderMinutes: reminderMinutes,
      createdAt: now,
      updatedAt: now,
    );

    await ref.read(habitRepositoryProvider).insertHabit(habit);

    await ref
        .read(dailyRewardNotifierProvider.notifier)
        .refreshForDate(DateTime.now());

    return true;
  }

  Future<void> toggle(String habitId, DateTime date) async {
    final repository = ref.read(habitRepositoryProvider);
    final dateKey = dateKeyof(date);

    final logsOfDay = await ref.read(habitLogsForDateProvider(dateKey).future);
    final isCompleted = logsOfDay.any((log) => log.habitId == habitId);

    if (isCompleted) {
      await repository.unmarkCompleted(habitId, dateKey);
    } else {
      await repository.markCompleted(
        HabitLog(
          id: _uuid.v4(),
          habitId: habitId,
          dateKey: dateKey,
          completedAt: DateTime.now(),
        ),
      );
    }

    await ref.read(dailyRewardNotifierProvider.notifier).refreshForDate(date);
  }

  Future<void> setCompleted(
    String habitId,
    DateTime date, {
    required bool isCompleted,
  }) async {
    final repository = ref.read(habitRepositoryProvider);
    final dateKey = dateKeyof(date);

    if (isCompleted) {
      await repository.markCompleted(
        HabitLog(
          id: _uuid.v4(),
          habitId: habitId,
          dateKey: dateKey,
          completedAt: DateTime.now(),
        ),
      );
    } else {
      await repository.unmarkCompleted(habitId, dateKey);
    }

    await ref.read(dailyRewardNotifierProvider.notifier).refreshForDate(date);
  }

  Future<void> archiveHabit(String habitId) async {
    await ref
        .read(habitRepositoryProvider)
        .archiveHabit(habitId, DateTime.now());

    await ref
        .read(dailyRewardNotifierProvider.notifier)
        .refreshForDate(DateTime.now());
  }

  Future<({HabitRow habit, List<HabitLog> logs})> deleteHabit(
    String habitId,
  ) async {
    final repository = ref.read(habitRepositoryProvider);

    final deletedHabit = await repository.deleteHabit(habitId);

    await ref
        .read(dailyRewardNotifierProvider.notifier)
        .refreshForDate(DateTime.now());

    return deletedHabit;
  }

  Future<void> restoreHabit(
    ({HabitRow habit, List<HabitLog> logs}) deletedHabit,
  ) async {
    final repository = ref.read(habitRepositoryProvider);

    await repository.restoreHabit(deletedHabit.habit, deletedHabit.logs);

    await ref
        .read(dailyRewardNotifierProvider.notifier)
        .refreshForDate(DateTime.now());
  }

  Future<bool> updateHabit(
    Habit habit, {
    required String title,
    required int reminderMinutes,
    List<int>? targetDays,
  }) async {
    final isCustomHabit = habit.templateKey == null;
    final trimmedTitle = title.trim();

    if (isCustomHabit && trimmedTitle.isEmpty) return false;

    final List<int> updatedTargetDays = targetDays == null
        ? habit.targetDays
        : List<int>.unmodifiable(targetDays);

    final reminderSettingsChanged =
        habit.reminderMinutes != reminderMinutes ||
        !listEquals(habit.targetDays, updatedTargetDays);

    final updatedHabit = habit.copyWith(
      title: isCustomHabit ? trimmedTitle : habit.title,
      reminderMinutes: reminderMinutes,
      targetDays: updatedTargetDays,
      updatedAt: DateTime.now(),
    );

    await ref.read(habitRepositoryProvider).updateHabit(updatedHabit);

    if (reminderSettingsChanged) {
      await ref
          .read(appNotificationNotifierProvider.notifier)
          .removeDismissedHabitNotification(
            habitId: habit.id,
            dateKey: dateKeyof(DateTime.now()),
          );
    }

    await ref
        .read(dailyRewardNotifierProvider.notifier)
        .refreshForDate(DateTime.now());

    return true;
  }
}
