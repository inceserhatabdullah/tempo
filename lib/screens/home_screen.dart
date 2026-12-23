import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_list_item.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final habitsAsync = ref.watch(allHabitsProvider);

    final pastDate = ref.watch(selectedPastHabitDateProvider);
    final dateNotifier = ref.read(selectedPastHabitDateProvider.notifier);
    final isToday = pastDate == null;
    final selectedDate = pastDate ?? DateTime.now();
    final selectedKey = dateKeyof(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.homeTitle),
        actions: const [NotificationBellButton()],
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: localizations.previousDayTooltip,
                onPressed: () => dateNotifier.shiftDays(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                MaterialLocalizations.of(context).formatFullDate(selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: localizations.nextDayTooltip,
                onPressed: isToday ? null : () => dateNotifier.shiftDays(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: habitsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(localizations.errorGeneric)),
              data: (habits) {
                final visibleHabits = habits.where((habit) {
                  final archivedAt = habit.archivedAt;
                  final wasCreated =
                      dateKeyof(habit.createdAt).compareTo(selectedKey) <= 0;
                  final wasNotArchived =
                      archivedAt == null ||
                      dateKeyof(archivedAt).compareTo(selectedKey) > 0;

                  return habit.isActiveOn(selectedDate) &&
                      wasCreated &&
                      wasNotArchived;
                }).toList();

                if (visibleHabits.isEmpty) {
                  return Center(
                    child: Text(
                      isToday
                          ? localizations.homeEmptyMessage
                          : localizations.pastDayEmptyMessage,
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: visibleHabits.length,
                  itemBuilder: (context, index) => HabitListItem(
                    key: ValueKey(visibleHabits[index].id),
                    habit: visibleHabits[index],
                    date: selectedDate,
                    isReadOnly: !isToday,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isToday
          ? FloatingActionButton(
              heroTag: 'addHabitButton',
              tooltip: localizations.addHabitTitle,
              onPressed: () => _openAddSheet(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
