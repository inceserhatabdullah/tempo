import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/providers/database_providers.dart';

/// Plans of a single day (`YYYY-MM-DD`). All-day items come first, then items
/// ordered by start time; the ordering is done by the repository query.
final plansForDateProvider = StreamProvider.family<List<PlanItem>, String>(
  (ref, dateKey) =>
      ref.watch(planRepositoryProvider).watchPlansForDate(dateKey),
);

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
