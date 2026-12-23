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
  DateTime build() => DateTime.now();

  void select(DateTime date) => state = date;

  void shiftDays(int dayCount) {
    state = DateTime(state.year, state.month, state.day + dayCount);
  }
}

class SelectedPastHabitDateNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void showToday() => state = null;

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
