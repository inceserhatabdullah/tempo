import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/screens/habit_dashboard_screen.dart';
import 'package:tempo/services/streak_calculator.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/habit_tile.dart';

class HabitListItem extends ConsumerWidget {
  const HabitListItem({
    super.key,
    required this.habit,
    required this.date,
    required this.isReadOnly,
    required this.index,
  });

  final Habit habit;
  final DateTime date;
  final bool isReadOnly;
  final int index;

  void _openDashboard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HabitDashboardScreen(habit: habit),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final localizedTitle = localizations.habitTitle(habit);

    final logs =
        ref.watch(habitLogsForHabitProvider(habit.id)).value ?? const [];

    final selectedDateKey = dateKeyof(date);

    final isCompletedOnSelectedDate = logs.any(
      (log) => log.dateKey == selectedDateKey,
    );

    final streak = StreakCalculator.calculate(
      habit: habit,
      logs: logs,
      today: DateTime.now(),
    );

    return HabitTile(
      title: localizedTitle,
      index: index,
      currentStreak: streak.current,
      isCompletedToday: isCompletedOnSelectedDate,
      isReadOnly: isReadOnly,
      reminderTime: TimeOfDay(
        hour: habit.reminderMinutes ~/ 60,
        minute: habit.reminderMinutes % 60,
      ),
      onCompletionToggled: () => ref
          .read(habitProviderNotifier.notifier)
          .setCompleted(
            habit.id,
            date,
            isCompleted: !isCompletedOnSelectedDate,
          ),
      onTitleTapped: () => _openDashboard(context),
    );
  }
}
