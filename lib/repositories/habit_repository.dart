import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/database/mappers/habit_log_mapper.dart';
import 'package:tempo/database/mappers/habit_mapper.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';

class HabitRepository {
  HabitRepository(this._database);

  final AppDatabase _database;

  Stream<List<Habit>> watchAllHabits() {
    final query = _database.select(_database.habitsTable)
      ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Stream<List<Habit>> watchActiveHabits() {
    final query = _database.select(_database.habitsTable)
      ..where((table) => table.archivedAt.isNull())
      ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Future<void> insertHabit(Habit habit) async {
    await _database.into(_database.habitsTable).insert(habit.toCompanion());
  }

  Future<void> updateHabit(Habit habit) async {
    await (_database.update(
      _database.habitsTable,
    )..where((table) => table.id.equals(habit.id))).write(habit.toCompanion());
  }

  Future<void> archiveHabit(String habitId, DateTime archivedAt) async {
    await (_database.update(
      _database.habitsTable,
    )..where((table) => table.id.equals(habitId))).write(
      HabitsTableCompanion(
        archivedAt: Value(archivedAt),
        updatedAt: Value(archivedAt),
      ),
    );
  }

  Future<({HabitRow habit, List<HabitLog> logs})> deleteHabit(
    String habitId,
  ) async {
    final habit = await (_database.select(
      _database.habitsTable,
    )..where((table) => table.id.equals(habitId))).getSingleOrNull();

    if (habit == null) {
      throw StateError('Habit not found: $habitId');
    }

    final logs = await watchLogsForHabit(habitId).first;

    await (_database.delete(
      _database.habitsTable,
    )..where((table) => table.id.equals(habitId))).go();

    return (habit: habit, logs: logs);
  }

  Future<void> restoreHabit(HabitRow habit, List<HabitLog> logs) async {
    await _database.transaction(() async {
      await _database
          .into(_database.habitsTable)
          .insert(habit.toCompanion(true));

      for (final log in logs) {
        await _database
            .into(_database.habitLogsTable)
            .insert(log.toCompanion());
      }
    });
  }

  Stream<List<HabitLog>> watchLogsForDate(String dateKey) {
    final query = _database.select(_database.habitLogsTable)
      ..where((table) => table.dateKey.equals(dateKey));

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Stream<List<HabitLog>> watchLogsForHabit(String habitId) {
    final query = _database.select(_database.habitLogsTable)
      ..where((table) => table.habitId.equals(habitId))
      ..orderBy([(table) => OrderingTerm.asc(table.dateKey)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Future<void> markCompleted(HabitLog log) async {
    await _database
        .into(_database.habitLogsTable)
        .insert(log.toCompanion(), mode: InsertMode.insertOrIgnore);
  }

  Future<void> unmarkCompleted(String habitId, String dateKey) async {
    await (_database.delete(_database.habitLogsTable)..where(
          (table) =>
              table.habitId.equals(habitId) & table.dateKey.equals(dateKey),
        ))
        .go();
  }

  Future<List<HabitLog>> getLogsBetweenDates(
    String startDateKey,
    String endDateKey,
  ) async {
    final query = _database.select(_database.habitLogsTable)
      ..where(
        (table) =>
            table.dateKey.isBiggerOrEqualValue(startDateKey) &
            table.dateKey.isSmallerOrEqualValue(endDateKey),
      );

    final rows = await query.get();
    return rows.map((row) => row.toModel()).toList();
  }
}
