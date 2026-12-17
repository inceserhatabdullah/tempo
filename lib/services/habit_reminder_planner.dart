import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_reminder.dart';

class HabitReminderPlanner {
  const HabitReminderPlanner({this.daysAhead = 7});

  final int daysAhead;

  List<HabitReminder> plan({
    required List<Habit> habits,
    required Set<String> completedTodayHabitIds,
    required DateTime datetime,
  }) {
    final reminders = <HabitReminder>[];

    for (var daysOffset = 0; daysOffset < daysAhead; daysOffset++) {
      final habitsByTime = <DateTime, List<Habit>>{};
      for (final habit in habits) {
        if (!habit.reminderEnabled || habit.archivedAt != null) continue;

        final scheduleAt = DateTime(
          datetime.year,
          datetime.month,
          datetime.day + daysOffset,
          0,
          habit.reminderMinutes,
        );

        final isDone =
            daysOffset == 0 && completedTodayHabitIds.contains(habit.id);
        final isPast = !scheduleAt.isAfter(datetime);
        final isActiveDay = habit.targetDays.contains(scheduleAt.weekday);
        if (isDone || isPast || !isActiveDay) continue;

        habitsByTime.putIfAbsent(scheduleAt, () => []).add(habit);
      }

      for (final entry in habitsByTime.entries) {
        reminders.add(
          HabitReminder(scheduledAt: entry.key, habits: entry.value),
        );
      }
    }

    return reminders;
  }
}
