import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/database/mappers/daily_reward_mapper.dart';
import 'package:tempo/models/daily_reward.dart';

class DailyRewardRepository {
  DailyRewardRepository(this._database);

  final AppDatabase _database;

  Stream<List<DailyReward>> watchAllRewards() {
    final query = _database.select(_database.dailyRewardsTable)
      ..orderBy([(table) => OrderingTerm.desc(table.dateKey)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Stream<DailyReward?> watchRewardForDate(String dateKey) {
    final query = _database.select(_database.dailyRewardsTable)
      ..where((table) => table.dateKey.equals(dateKey));

    return query.watch().map(
      (rows) => rows.isEmpty ? null : rows.first.toModel(),
    );
  }

  Future<DailyReward?> getRewardForDate(String dateKey) async {
    final query = _database.select(_database.dailyRewardsTable)
      ..where((table) => table.dateKey.equals(dateKey));

    final row = await query.getSingleOrNull();

    return row?.toModel();
  }

  Future<void> saveReward(DailyReward reward) async {
    await _database
        .into(_database.dailyRewardsTable)
        .insertOnConflictUpdate(reward.toCompanion());
  }

  Future<List<DailyReward>> getRewardsBetweenDates(
    String startDateKey,
    String endDateKey,
  ) async {
    final query = _database.select(_database.dailyRewardsTable)
      ..where(
        (table) =>
            table.dateKey.isBiggerOrEqualValue(startDateKey) &
            table.dateKey.isSmallerOrEqualValue(endDateKey),
      );

    final rows = await query.get();

    return rows.map((row) => row.toModel()).toList();
  }
}
