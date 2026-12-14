import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/plan_item.dart';

class PlanNotifier extends Notifier<List<PlanItem>> {
  @override
  List<PlanItem> build() => const [];

  void addPlan(PlanItem plan) {
    state = [...state, plan];
  }

  void toggleDone(String planId) {
    state = [
      for (final plan in state)
        if (plan.id == planId) _withToggledDone(plan) else plan,
    ];
  }

  void removePlan(String planId) {
    state = state.where((plan) => plan.id != planId).toList();
  }

  void updatePlan(PlanItem updatedPlan) {
    state = [
      for (final plan in state)
        if (plan.id == updatedPlan.id) updatedPlan else plan,
    ];
  }

  PlanItem _withToggledDone(PlanItem plan) {
    return PlanItem(
      id: plan.id,
      title: plan.title,
      note: plan.note,
      dateKey: plan.dateKey,
      startMinutes: plan.startMinutes,
      durationMinutes: plan.durationMinutes,
      reminderOffsetMinutes: plan.reminderOffsetMinutes,
      isDone: !plan.isDone,
      createdAt: plan.createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

final planProvider = NotifierProvider<PlanNotifier, List<PlanItem>>(
  PlanNotifier.new,
);

/// Plans of a single day: all-day items first, then by start time.
final plansForDateProvider = Provider.family<List<PlanItem>, String>((
  ref,
  dateKey,
) {
  final plans = ref
      .watch(planProvider)
      .where((plan) => plan.dateKey == dateKey)
      .toList();

  // -1 places all-day items before midnight (minute 0).
  plans.sort((a, b) => (a.startMinutes ?? -1).compareTo(b.startMinutes ?? -1));
  return plans;
});
