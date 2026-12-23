import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/notifiers/main_tab_notifiers.dart';

final selectedMainTabProvider =
    NotifierProvider<SelectedMainTabNotifier, MainTab>(
      SelectedMainTabNotifier.new,
    );

final selectedPlanDateProvider =
    NotifierProvider<SelectedPlanDateNotifier, DateTime>(
      SelectedPlanDateNotifier.new,
    );

final selectedPastHabitDateProvider =
    NotifierProvider<SelectedPastHabitDateNotifier, DateTime?>(
      SelectedPastHabitDateNotifier.new,
    );

