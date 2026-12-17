import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/constants/app_constants.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:uuid/uuid.dart';

/// Command-only notifier: applies business rules and writes through the
/// repository. Reading is done via [activeHabitsProvider] and
/// [habitLogsForDateProvider], so the database stays the single source of truth.
final habitProviderNotifier = NotifierProvider<HabitNotifier, void>(
  HabitNotifier.new,
);

class HabitNotifier extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  /// Returns `false` when a business rule rejects the habit.
  Future<bool> addHabit({
    required String title,
    required List<int> targetDays,
    String? templateKey,
    int reminderMinutes = 21 * 60,
  }) async {
    final activeHabits = await ref.read(activeHabitsProvider.future);

    // Rule: at most N active habits, predefined or custom.
    if (activeHabits.length >= appConstant.maxActiveHabits) return false;

    // Rule: a predefined habit can be tracked only once.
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
    return true;
  }

  /// Marks the habit as done for [date], or removes the mark if already done.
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
  }

  /// Marks the habit as done or not done for [date].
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
  }

  /// Soft-deletes the habit: it disappears from the active list but its
  /// completion logs are kept for future statistics.
  Future<void> archiveHabit(String habitId) {
    return ref
        .read(habitRepositoryProvider)
        .archiveHabit(habitId, DateTime.now());
  }

  /// Updates the editable fields of a habit.
  /// Returns false if a custom habit would end up with an empty title.
  Future<bool> updateHabit(
    Habit habit, {
    required String title,
    required int reminderMinutes,
  }) async {
    final isCustomHabit = habit.templateKey == null;
    final trimmedTitle = title.trim();

    if (isCustomHabit && trimmedTitle.isEmpty) return false;

    final updatedHabit = habit.copyWith(
      // Template titles are localized via templateKey, so keep them untouched.
      title: isCustomHabit ? trimmedTitle : habit.title,
      reminderMinutes: reminderMinutes,
      updatedAt: DateTime.now(),
    );

    await ref.read(habitRepositoryProvider).updateHabit(updatedHabit);
    return true;
  }
}
