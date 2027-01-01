import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';

typedef Streak = ({int current, int longest});

abstract final class StreakCalculator {
  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static Streak calculate({
    required Habit habit,
    required Iterable<HabitLog> logs,
    required DateTime today,
  }) {
    final normalizedToday = _dateOnly(today);
    final createdDate = _dateOnly(habit.createdAt);
    final archivedDate = habit.archivedAt == null
        ? null
        : _dateOnly(habit.archivedAt!);

    final endDate =
        archivedDate != null && !archivedDate.isAfter(normalizedToday)
        ? _addDays(archivedDate, -1)
        : normalizedToday;

    if (createdDate.isAfter(endDate)) {
      return (current: 0, longest: 0);
    }

    final completed = <String>{
      for (final log in logs)
        if (log.habitId == habit.id) log.dateKey,
    };

    var current = 0;
    var longest = 0;

    for (
      var date = createdDate;
      !date.isAfter(endDate);
      date = _addDays(date, 1)
    ) {
      if (!habit.isActiveOn(date)) continue;

      final key = dateKeyof(date);

      if (completed.contains(key)) {
        current++;
        if (current > longest) {
          longest = current;
        }
      } else if (date != normalizedToday) {
        current = 0;
      }
    }

    return (current: current, longest: longest);
  }
}
