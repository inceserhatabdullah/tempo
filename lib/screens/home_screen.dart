import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_provider.dart';
import 'package:tempo/services/streak_calculator.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_template_title.dart';
import 'package:tempo/widgets/habit_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final habitState = ref.watch(habitProvider);
    final today = DateTime.now();

    final todayHabits = habitState.habits
        .where((habit) => !habit.isArchived && habit.isActiveOn(today))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(localizations.homeTitle)),
      body: todayHabits.isEmpty
          ? Center(child: Text(localizations.homeEmptyMessage))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: todayHabits.length,
              itemBuilder: (context, index) {
                final habit = todayHabits[index];
                final streak = StreakCalculator.calculate(
                  habit: habit,
                  logs: habitState.logs,
                  today: today,
                );

                final isCompletedToday = ref
                    .read(habitProvider.notifier)
                    .isCompletedOn(habit.id, today);

                return HabitTile(
                  title: localizations.habitTitle(habit),
                  currentStreak: streak.current,
                  isCompletedToday: isCompletedToday,
                  reminderTime: TimeOfDay(
                    hour: habit.reminderMinutes ~/ 60,
                    minute: habit.reminderMinutes % 60,
                  ),
                  onCompletionToggled: () =>
                      ref.read(habitProvider.notifier).toggle(habit.id, today),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: localizations.addHabitTitle,
        onPressed: () {
          if (!ref.read(habitProvider.notifier).canAddHabit) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.habitLimitMessage)),
            );
            return;
          }

          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const AddHabitSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
