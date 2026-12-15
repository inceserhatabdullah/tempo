import 'package:drift/drift.dart';
import 'package:tempo/database/converters/int_list_converter.dart';

@DataClassName('HabitRow')
class HabitsTable extends Table {
  @override
  String get tableName => 'habits';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();

  /// Null means a user-defined habit.
  TextColumn get templateKey => text().nullable()();

  /// Active weekdays, 1 = Monday ... 7 = Sunday.
  TextColumn get targetDays => text().map(const IntListConverter())();

  /// Minutes since midnight. Default is 21:00 (21 * 60).
  IntColumn get reminderMinutes =>
      integer().withDefault(const Constant(1260))();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Null means the habit is active.
  DateTimeColumn get archivedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
