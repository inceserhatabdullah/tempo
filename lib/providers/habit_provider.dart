import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/constants/app_constants.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/models/habit_log.dart';
import 'package:uuid/uuid.dart';

typedef HabitState = ({List<Habit> habits, List<HabitLog> logs});

final habitProvider = NotifierProvider<HabitNotifier, HabitState>(
  HabitNotifier.new,
);

class HabitNotifier extends Notifier<HabitState> {
  static const _uuid = Uuid();

  @override
  HabitState build() {
    // TODO: Remove this sample data once the add-habit sheet exists.
    final now = DateTime.now();

    return (
      habits: [
        Habit(
          id: _uuid.v4(),
          title: 'Sample habit',
          targetDays: const [1, 2, 3, 4, 5, 6, 7],
          reminderMinutes: 21 * 60,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      logs: const [],
    );
  }

  bool addHabit({
    required String title,
    required List<int> targetDays,
    int reminderMinutes = 21 * 60,
  }) {
    final activeCount = state.habits.where((habit) => !habit.isArchived).length;

    if (activeCount >= appConstant.maxActiveHabits) return false;

    final now = DateTime.now();
    final habit = Habit(
      id: _uuid.v4(),
      title: title,
      targetDays: List.unmodifiable(targetDays),
      reminderMinutes: reminderMinutes,
      createdAt: now,
      updatedAt: now,
    );

    state = (habits: [...state.habits, habit], logs: state.logs);

    return true;
  }

  void toggle(String habitId, DateTime dateTime) {
    final key = dateKeyof(dateTime);

    bool matches(HabitLog log) => log.habitId == habitId && log.dateKey == key;

    final logs = state.logs.any(matches)
        ? state.logs.where((log) => !matches(log)).toList()
        : [
            ...state.logs,
            HabitLog(
              id: _uuid.v4(),
              habitId: habitId,
              dateKey: key,
              completedAt: DateTime.now(),
            ),
          ];
    state = (habits: state.habits, logs: logs);
  }

  bool isCompletedOn(String habitId, DateTime date) {
    final key = dateKeyof(date);
    return state.logs.any(
      (log) => log.habitId == habitId && log.dateKey == key,
    );
  }
}
