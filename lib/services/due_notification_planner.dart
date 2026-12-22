import 'package:tempo/enums/notification_type.dart'; // Adjust to your path.
import 'package:tempo/functions/date_key.dart'; // Adjust to your path.
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/notification_candidate.dart';
import 'package:tempo/models/plan_item.dart';

/// Finds today's reminders whose time has already passed.
class DueNotificationPlanner {
  const DueNotificationPlanner();

  List<NotificationCandidate> plan({
    required List<Habit> habits,
    required Set<String> completedTodayHabitIds,
    required List<PlanItem> plans,
    required DateTime now,
  }) {
    final todayKey = dateKeyof(now);
    final minutesSinceMidnight = now.hour * 60 + now.minute;
    final candidates = <NotificationCandidate>[];

    for (final habit in habits) {
      final isDue =
          habit.reminderEnabled &&
          habit.archivedAt == null &&
          habit.targetDays.contains(now.weekday) &&
          habit.reminderMinutes <= minutesSinceMidnight &&
          !completedTodayHabitIds.contains(habit.id);

      if (isDue) {
        candidates.add(
          NotificationCandidate(
            type: NotificationType.habit,
            sourceId: habit.id,
            dateKey: todayKey,
          ),
        );
      }
    }

    for (final plan in plans) {
      final startMinutes = plan.startMinutes;
      final offsetMinutes = plan.reminderOffsetMinutes;
      if (plan.dateKey != todayKey ||
          plan.isDone ||
          startMinutes == null ||
          offsetMinutes == null) {
        continue;
      }

      if (startMinutes - offsetMinutes <= minutesSinceMidnight) {
        candidates.add(
          NotificationCandidate(
            type: NotificationType.plan,
            sourceId: plan.id,
            dateKey: todayKey,
          ),
        );
      }
    }

    return candidates;
  }
}
