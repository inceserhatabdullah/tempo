import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_template.dart';
import 'package:tempo/extensions/habit_template_icon.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/habit.dart';
import 'package:tempo/notifiers/habit_notifiers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/screens/habit_dashboard_screen.dart';
import 'package:tempo/services/streak_calculator.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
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
    final colorScheme = Theme.of(context).colorScheme;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: colorScheme.scrim.withValues(alpha: 0.48),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 28,
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          clipBehavior: Clip.none,
          child: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.sizeOf(dialogContext).height * 0.86,
            child: HabitDashboardScreen(habit: habit),
          ),
        );
      },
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

    final template = habit.templateKey == null
        ? null
        : HabitTemplate.values
              .where((item) => item.name == habit.templateKey)
              .firstOrNull;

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
      icon: template?.icon ?? Icons.check_circle_outline_rounded,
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
