import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/models/habit_log.dart';

extension HabitLogRowMapper on HabitLogRow {
  HabitLog toModel() {
    return HabitLog(
      id: id,
      habitId: habitId,
      dateKey: dateKey,
      completedAt: completedAt,
    );
  }
}

extension HabitLogModelMapper on HabitLog {
  HabitLogsTableCompanion toCompanion() {
    return HabitLogsTableCompanion(
      id: Value(id),
      habitId: Value(habitId),
      dateKey: Value(dateKey),
      completedAt: Value(completedAt),
    );
  }
}
