import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/repositories/daily_reward_repository.dart';
import 'package:tempo/repositories/habit_repository.dart';
import 'package:tempo/repositories/notification_repository.dart';
import 'package:tempo/repositories/plan_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(database.close);
  return database;
});

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => HabitRepository(ref.watch(appDatabaseProvider)),
);

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => PlanRepository(ref.watch(appDatabaseProvider)),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(appDatabaseProvider)),
);

final dailyRewardRepositoryProvider = Provider<DailyRewardRepository>(
  (ref) => DailyRewardRepository(ref.watch(appDatabaseProvider)),
);
