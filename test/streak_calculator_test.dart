import 'package:flutter_test/flutter_test.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:tempo/services/streak_calculator.dart';

void main() {
  // December 7, 2026 is a Monday.
  Streak evaluateStreakForDecember(
    List<int> completedDays,
    int currentDayOfMonth, {
    List<int>? activeWeekdays,
  }) {
    final habit = Habit(
      id: 'habit-1',
      title: 'Daily Reading',
      targetDays: activeWeekdays ?? [1, 2, 3, 4, 5, 6, 7],
      reminderMinutes: 1260,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );

    final logs = [
      for (final day in completedDays)
        HabitLog(
          id: 'log-$day',
          habitId: 'habit-1',
          dateKey: '2026-12-${day.toString().padLeft(2, '0')}',
          completedAt: DateTime(2026, 12, day),
        ),
    ];

    return StreakCalculator.calculate(
      habit: habit,
      logs: logs,
      today: DateTime(2026, 12, currentDayOfMonth),
    );
  }

  test('preserves current streak when today is not completed yet', () {
    expect(evaluateStreakForDecember([7, 8], 9).current, 2);
  });

  test(
    'resets current streak when yesterday was missed while keeping longest',
    () {
      expect(evaluateStreakForDecember([7, 8], 10), (current: 0, longest: 2));
    },
  );

  test('does not break streak on inactive target days', () {
    expect(
      evaluateStreakForDecember(
        [7, 9, 11],
        13,
        activeWeekdays: [1, 3, 5],
      ).current,
      3,
    );
  });

  test('returns zero streak when there are no logs', () {
    expect(evaluateStreakForDecember([], 9), (current: 0, longest: 0));
  });
}
