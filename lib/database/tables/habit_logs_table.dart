import 'package:drift/drift.dart';
import 'habits_table.dart';

@DataClassName('HabitLogRow')
class HabitLogsTable extends Table {
  @override
  String get tableName => 'habit_logs';

  TextColumn get id => text()();

  /// Deleting a habit also deletes its logs.
  TextColumn get habitId =>
      text().references(HabitsTable, #id, onDelete: KeyAction.cascade)();

  /// Local calendar day in YYYY-MM-DD format.
  TextColumn get dateKey => text()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  /// Business rule: at most one log per habit per day.
  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, dateKey},
  ];
}
