import 'package:drift/drift.dart';

@DataClassName('PlanItemRow')
class PlanItemsTable extends Table {
  @override
  String get tableName => 'plan_items';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();

  /// Plan day in YYYY-MM-DD format.
  TextColumn get dateKey => text()();

  /// Minutes since midnight. Null means an all-day plan.
  IntColumn get startMinutes => integer().nullable()();

  IntColumn get durationMinutes => integer()
      .withDefault(const Constant(30))
      // ignore: recursive_getters
      .check(durationMinutes.isBiggerThanValue(0))();

  /// Null = reminder off, 0 = at start time. Requires startMinutes.
  IntColumn get reminderOffsetMinutes => integer().nullable()();

  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
