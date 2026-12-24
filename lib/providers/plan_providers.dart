import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/providers/database_providers.dart';

/// Plans of a single day (`YYYY-MM-DD`).
final plansForDateProvider = StreamProvider.family<List<PlanItem>, String>(
  (ref, dateKey) =>
      ref.watch(planRepositoryProvider).watchPlansForDate(dateKey),
);

/// Plans within a calendar month.
final plansForMonthProvider =
    StreamProvider.family<
      List<PlanItem>,
      ({String fromDateKey, String toDateKey})
    >((ref, range) {
      return ref
          .watch(planRepositoryProvider)
          .watchPlansInrange(
            fromDateKey: range.fromDateKey,
            toDateKey: range.toDateKey,
          );
    });

final upcomingPlansProvider = StreamProvider<List<PlanItem>>((ref) {
  final today = DateTime.now();
  final lastDay = DateTime(today.year, today.month, today.day + 7);

  return ref
      .watch(planRepositoryProvider)
      .watchPlansInrange(
        fromDateKey: dateKeyof(today),
        toDateKey: dateKeyof(lastDay),
      );
});
