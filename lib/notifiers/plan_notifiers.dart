import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/providers/database_providers.dart';

/// Command-only notifier: applies plan business rules and writes through the
/// repository. Reading is done via `plansForDateProvider`.
final planProviderNotifier = NotifierProvider<PlanNotifier, void>(PlanNotifier.new);

class PlanNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> addPlan(PlanItem plan) {
    return ref.read(planRepositoryProvider).insertPlan(_withRulesApplied(plan));
  }

  Future<void> updatePlan(PlanItem plan) {
    return ref.read(planRepositoryProvider).updatePlan(_withRulesApplied(plan));
  }

  Future<void> setDone(
    String planId, {
    required bool isDone,
    required DateTime updatedAt,
  }) {
    return ref
        .read(planRepositoryProvider)
        .setPlanDone(planId, updatedAt: updatedAt, isDone: isDone);
  }

  Future<void> removePlan(String planId) {
    return ref.read(planRepositoryProvider).deletePlan(planId);
  }

  /// Undo for [removePlan]. The repository keeps the original `id`, so the
  /// plan returns exactly as it was.
  Future<void> restorePlan(PlanItem plan) {
    return ref.read(planRepositoryProvider).insertPlan(plan);
  }

  /// Rule: an all-day plan (no start time) cannot have a reminder.
  PlanItem _withRulesApplied(PlanItem plan) {
    if (plan.startMinutes != null || plan.reminderOffsetMinutes == null) {
      return plan;
    }

    return PlanItem(
      id: plan.id,
      title: plan.title,
      note: plan.note,
      dateKey: plan.dateKey,
      startMinutes: plan.startMinutes,
      durationMinutes: plan.durationMinutes,
      reminderOffsetMinutes: null,
      isDone: plan.isDone,
      createdAt: plan.createdAt,
      updatedAt: plan.updatedAt,
    );
  }
}
