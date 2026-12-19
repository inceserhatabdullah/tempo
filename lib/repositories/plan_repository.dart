import 'package:drift/drift.dart';
import 'package:tempo/database/app_database.dart';
import 'package:tempo/database/mappers/plan_item_mapper.dart';
import 'package:tempo/models/plan_item.dart';

class PlanRepository {
  PlanRepository(this._database);

  final AppDatabase _database;

  Stream<List<PlanItem>> watchPlansForDate(String dateKey) {
    final query = _database.select(_database.planItemsTable)
      ..where((table) => table.dateKey.equals(dateKey))
      ..orderBy([
        (table) => OrderingTerm.asc(table.startMinutes),
        (table) => OrderingTerm.asc(table.createdAt),
      ]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  Future<void> insertPlan(PlanItem plan) async {
    await _database.into(_database.planItemsTable).insert(plan.toCompanion());
  }

  Future<void> updatePlan(PlanItem plan) async {
    await (_database.update(
      _database.planItemsTable,
    )..where((table) => table.id.equals(plan.id))).write(plan.toCompanion());
  }

  Future<void> setPlanDone(
    String planId, {
    required bool isDone,
    required DateTime updatedAt,
  }) async {
    await (_database.update(
      _database.planItemsTable,
    )..where((table) => table.id.equals(planId))).write(
      PlanItemsTableCompanion(
        isDone: Value(isDone),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> deletePlan(String planId) async {
    await (_database.delete(
      _database.planItemsTable,
    )..where((table) => table.id.equals(planId))).go();
  }

  Stream<List<PlanItem>> watchPlansInrange({
    required String fromDateKey,
    required String toDateKey,
  }) {
    final query = _database.select(_database.planItemsTable)
      ..where(
        (table) =>
            table.dateKey.isBiggerOrEqualValue(fromDateKey) &
            table.dateKey.isSmallerOrEqualValue(toDateKey),
      );

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }
}
