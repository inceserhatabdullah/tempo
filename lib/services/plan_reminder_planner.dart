import 'package:tempo/models/plan_item.dart';
import 'package:tempo/models/plan_reminder.dart';

class PlanReminderPlanner {
  const PlanReminderPlanner();

  List<PlanReminder> plan({
    required List<PlanItem> plans,
    required DateTime now,
  }) {
    final reminders = <PlanReminder>[];

    for (final plan in plans) {
      final startMinutes = plan.startMinutes;
      final offsetMinutes = plan.reminderOffsetMinutes;

      if (plan.isDone || startMinutes == null || offsetMinutes == null) {
        continue;
      }

      final day = DateTime.parse(plan.dateKey);
      final scheduledAt = DateTime(
        day.year,
        day.month,
        day.day,
        0,
        startMinutes - offsetMinutes,
      );

      if (!scheduledAt.isAfter(now)) continue;

      reminders.add(
        PlanReminder(
          planId: plan.id,
          title: plan.title,
          scheduledAt: scheduledAt,
        ),
      );
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return reminders;
  }
}
