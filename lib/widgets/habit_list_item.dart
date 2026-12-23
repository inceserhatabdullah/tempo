import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/services/streak_calculator.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/habit_tile.dart';

/// Connects a single [Habit] to its completion logs and renders a [HabitTile].
class HabitListItem extends ConsumerWidget {
  const HabitListItem({
    super.key,
    required this.habit,
    required this.date,
    required this.isReadOnly,
  });

  final Habit habit;
  final DateTime date;
  final bool isReadOnly;

  Future<void> _openEditSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddHabitSheet(habit: habit),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final localizations = AppLocalizations.of(context);

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.habitDeleteConfirmTitle),
        content: Text(localizations.habitDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.habitDelete),
          ),
        ],
      ),
    );

    if (isConfirmed != true) return;

    await ref.read(habitProviderNotifier.notifier).archiveHabit(habit.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);

    // While loading, an empty list is used to avoid a loading spinner per row.
    final logs =
        ref.watch(habitLogsForHabitProvider(habit.id)).value ?? const [];

    // The streak always reflects the current state, not the selected day.
    final today = DateTime.now();

    final selectedDateKey = dateKeyof(date);
    final isCompletedOnSelectedDate = logs.any(
      (log) => log.dateKey == selectedDateKey,
    );
    final streak = StreakCalculator.calculate(
      habit: habit,
      logs: logs,
      today: today,
    );

    return HabitTile(
      title: localizations.habitTitle(habit),
      currentStreak: streak.current,
      isCompletedToday: isCompletedOnSelectedDate,
      isReadOnly: isReadOnly,
      reminderTime: TimeOfDay(
        hour: habit.reminderMinutes ~/ 60,
        minute: habit.reminderMinutes % 60,
      ),
      onCompletionToggled: () => ref
          .read(habitProviderNotifier.notifier)
          .setCompleted(habit.id, date, isCompleted: !isCompletedOnSelectedDate,
          ),
      onDeleteRequested: () => _confirmDelete(context, ref),
      onEditRequested: () => _openEditSheet(context),
    );
  }
}
