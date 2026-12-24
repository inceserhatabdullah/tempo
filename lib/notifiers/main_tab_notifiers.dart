import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/functions/date_key.dart';

class SelectedMainTabNotifier extends Notifier<MainTab> {
  @override
  MainTab build() => MainTab.habit;

  void select(MainTab tab) => state = tab;
}

class SelectedPlanDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void select(DateTime date) {
    state = DateTime(date.year, date.month, date.day);
  }

  void shiftDays(int dayCount) {
    state = DateTime(state.year, state.month, state.day + dayCount);
  }

  void shiftMonths(int monthCount) {
    final targetMonth = DateTime(state.year, state.month + monthCount, 1);

    final lastDay = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;

    final day = state.day > lastDay ? lastDay : state.day;

    state = DateTime(targetMonth.year, targetMonth.month, day);
  }

  void selectToday() {
    final now = DateTime.now();
    state = DateTime(now.year, now.month, now.day);
  }
}

class SelectedPastHabitDateNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void showToday() => state = null;

  void select(DateTime date) {
    final selectedDate = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    state = dateKeyof(selectedDate) == dateKeyof(today) ? null : selectedDate;
  }

  void shiftDays(int dayCount) {
    final now = DateTime.now();
    final current = state ?? now;

    final target = DateTime(
      current.year,
      current.month,
      current.day + dayCount,
    );

    state = dateKeyof(target) == dateKeyof(now) ? null : target;
  }
}
