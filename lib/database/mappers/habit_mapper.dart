import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/models/habit.dart';

extension HabbitRowMapper on HabitRow {
  Habit toModel() {
    return Habit(
      id: id,
      title: title,
      description: description,
      templateKey: templateKey,
      targetDays: targetDays,
      reminderMinutes: reminderMinutes,
      reminderEnabled: reminderEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
      archivedAt: archivedAt,
    );
  }
}

extension HabitModelMapper on Habit {
  HabitsTableCompanion toCompanion() {
    return HabitsTableCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      templateKey: Value(templateKey),
      targetDays: Value(targetDays),
      reminderMinutes: Value(reminderMinutes),
      reminderEnabled: Value(reminderEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      archivedAt: Value(archivedAt),
    );
  }
}
