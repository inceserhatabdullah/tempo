import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:tempo/database/converters/int_list_converter.dart';

import 'tables/app_notifications_table.dart';
import 'tables/habit_logs_table.dart';
import 'tables/habits_table.dart';
import 'tables/plan_items_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [HabitsTable, HabitLogsTable, PlanItemsTable, AppNotificationsTable],
)
class AppDatabase extends _$AppDatabase {
  // Uses the on-device SQLite file by default. Tests can pass an
  // in-memory executor instead.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tempo'));

  // increase this number whenever a table changes after release

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless this is enabled on every
      // connection. Needed for the habit -> habit log cascade delete.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
