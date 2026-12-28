import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/models/daily_reward.dart';

extension DailyRewardDataMapper on DailyRewardsTableData {
  DailyReward toModel() {
    return DailyReward(
      dateKey: dateKey,
      plannedCount: plannedCount,
      completedCount: completedCount,
      earnedAt: earnedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      celebrated: celebrated,
    );
  }
}

extension DailyRewardModelMapper on DailyReward {
  DailyRewardsTableCompanion toCompanion() {
    return DailyRewardsTableCompanion(
      dateKey: Value(dateKey),
      plannedCount: Value(plannedCount),
      completedCount: Value(completedCount),
      earnedAt: Value(earnedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      celebrated: Value(celebrated),
    );
  }
}
