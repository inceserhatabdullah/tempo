import 'package:drift/drift.dart';

class DailyRewardsTable extends Table {
  TextColumn get dateKey => text()();

  IntColumn get plannedCount => integer()();

  IntColumn get completedCount => integer()();

  DateTimeColumn get earnedAt => dateTime().nullable()();

  BoolColumn get celebrated => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {dateKey};
}
