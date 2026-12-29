import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:tempo/database/converters/int_list_converter.dart';

import 'tables/app_notifications_table.dart';
import 'tables/habit_logs_table.dart';
import 'tables/habits_table.dart';
import 'tables/plan_items_table.dart';
import 'tables/daily_rewards_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    HabitsTable,
    HabitLogsTable,
    PlanItemsTable,
    AppNotificationsTable,
    DailyRewardsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tempo'));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(dailyRewardsTable);
      }

      if (from >= 2 && from < 4) {
        await m.addColumn(dailyRewardsTable, dailyRewardsTable.celebrated);
      }

      if (from >= 2 && from < 5) {
        await m.alterTable(TableMigration(dailyRewardsTable));
      }

      if (from < 6) {
        await m.addColumn(
          appNotificationsTable,
          appNotificationsTable.dismissedAt,
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
