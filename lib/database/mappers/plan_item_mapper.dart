import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/models/plan_item.dart';

extension PlanItemRowMapper on PlanItemRow {
  PlanItem toModel() {
    return PlanItem(
      id: id,
      title: title,
      note: note,
      dateKey: dateKey,
      startMinutes: startMinutes,
      durationMinutes: durationMinutes,
      reminderOffsetMinutes: reminderOffsetMinutes,
      isDone: isDone,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension PlanItemModelMapper on PlanItem {
  PlanItemsTableCompanion toCompanion() {
    return PlanItemsTableCompanion(
      id: Value(id),
      title: Value(title),
      note: Value(note),
      dateKey: Value(dateKey),
      startMinutes: Value(startMinutes),
      durationMinutes: Value(durationMinutes),
      reminderOffsetMinutes: Value(reminderOffsetMinutes),
      isDone: Value(isDone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}
