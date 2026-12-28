import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/daily_reward_calculator.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/daily_reward.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/providers/habit_providers.dart';

final dailyRewardNotifierProvider = NotifierProvider<DailyRewardNotifier, void>(
  DailyRewardNotifier.new,
);

final dailyRewardCelebrationProvider =
    NotifierProvider<DailyRewardCelebrationNotifier, bool>(
      DailyRewardCelebrationNotifier.new,
    );

class DailyRewardCelebrationNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void show() {
    state = true;
  }

  void clear() {
    state = false;
  }
}

class DailyRewardNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> refreshForDate(DateTime date) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);

    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    if (normalizedDate.isAfter(normalizedToday)) return;

    final dateKey = dateKeyof(normalizedDate);
    final repository = ref.read(dailyRewardRepositoryProvider);

    final existing = await repository.getRewardForDate(dateKey);

    // Geçmiş günlerin kayıtları değiştirilemez.
    if (existing != null && normalizedDate.isBefore(normalizedToday)) {
      return;
    }

    ref.invalidate(allHabitsProvider);
    final habits = await ref.read(allHabitsProvider.future);

    ref.invalidate(habitLogsForDateProvider(dateKey));

    final logs = await ref.read(habitLogsForDateProvider(dateKey).future);

    final result = DailyRewardCalculator.calculate(
      habits: habits,
      logs: logs,
      date: normalizedDate,
    );
    final alreadyCelebrated = existing?.celebrated ?? false;

    final shouldCelebrate =
        normalizedDate == normalizedToday &&
        result.isCompleted &&
        !alreadyCelebrated;

    final now = DateTime.now();

    final earnedAt = result.isCompleted ? existing?.earnedAt ?? now : null;

    await repository.saveReward(
      DailyReward(
        dateKey: dateKey,
        plannedCount: result.plannedCount,
        completedCount: result.completedCount,
        earnedAt: earnedAt,
        celebrated: alreadyCelebrated || shouldCelebrate,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      ),
    );

    if (shouldCelebrate) {
      ref.read(dailyRewardCelebrationProvider.notifier).show();
    }
  }

  DateTime? _completionTime(Iterable<HabitLog> logs) {
    if (logs.isEmpty) return null;

    final completionTimes = logs.map((log) => log.completedAt).toList()..sort();

    return completionTimes.last;
  }

  Future<void> syncHistoricalRewards() async {
    final habits = await ref.read(allHabitsProvider.future);

    if (habits.isEmpty) return;

    final today = DateTime.now();

    final yesterday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 1));

    final firstCreatedDate = habits
        .map(
          (habit) => DateTime(
            habit.createdAt.year,
            habit.createdAt.month,
            habit.createdAt.day,
          ),
        )
        .reduce((a, b) => a.isBefore(b) ? a : b);

    if (firstCreatedDate.isAfter(yesterday)) return;

    final startKey = dateKeyof(firstCreatedDate);
    final endKey = dateKeyof(yesterday);

    final habitRepository = ref.read(habitRepositoryProvider);
    final rewardRepository = ref.read(dailyRewardRepositoryProvider);

    final logs = await habitRepository.getLogsBetweenDates(startKey, endKey);

    final existingRewards = await rewardRepository.getRewardsBetweenDates(
      startKey,
      endKey,
    );

    final existingKeys = existingRewards
        .map((reward) => reward.dateKey)
        .toSet();

    final logsByDate = <String, List<HabitLog>>{};

    for (final log in logs) {
      logsByDate.putIfAbsent(log.dateKey, () => []).add(log);
    }

    for (
      var date = firstCreatedDate;
      !date.isAfter(yesterday);
      date = date.add(const Duration(days: 1))
    ) {
      final key = dateKeyof(date);

      if (existingKeys.contains(key)) continue;

      final dayLogs = logsByDate[key] ?? [];

      final result = DailyRewardCalculator.calculate(
        habits: habits,
        logs: dayLogs,
        date: date,
      );

      final now = DateTime.now();

      await rewardRepository.saveReward(
        DailyReward(
          dateKey: key,
          plannedCount: result.plannedCount,
          completedCount: result.completedCount,
          earnedAt: result.isCompleted ? _completionTime(dayLogs) : null,
          celebrated: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }
}
