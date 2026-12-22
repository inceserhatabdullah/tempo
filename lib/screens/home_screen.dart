import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_list_item.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Null means "today", so the screen stays correct after midnight.
  DateTime? _pastDate;

  void _shiftDay(int offset) {
    final now = DateTime.now();
    final current = _pastDate ?? now;
    // Calendar arithmetic avoids daylight saving time issues.
    final target = DateTime(current.year, current.month, current.day + offset);

    setState(() {
      _pastDate = dateKeyof(target) == dateKeyof(now) ? null : target;
    });
  }

  void _openAddSheet() {
    if (!ref.read(canAddHabitProvider)) {
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localizations.habitLimitMessage)));
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final habitsAsync = ref.watch(allHabitsProvider);
    ref.watch(canAddHabitProvider);
    final isToday = _pastDate == null;
    final selectedDate = _pastDate ?? DateTime.now();
    final selectedKey = dateKeyof(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.homeTitle),
        actions: [NotificationBellButton()],
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: localizations.previousDayTooltip,
                onPressed: () => _shiftDay(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: localizations.nextDayTooltip,
                onPressed: isToday ? null : () => _shiftDay(1),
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
              tooltip: localizations.addHabitTitle,
              onPressed: _openAddSheet,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
