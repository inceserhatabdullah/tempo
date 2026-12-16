import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/habit_list_item.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final habitsAsync = ref.watch(activeHabitsProvider);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(localizations.homeTitle)),
      body: habitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text(localizations.errorGeneric)),
        data: (habits) {
          final todayHabits = habits
              .where((habit) => habit.isActiveOn(today))
              .toList();

          if (todayHabits.isEmpty) {
            return Center(child: Text(localizations.homeEmptyMessage));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: todayHabits.length,
            itemBuilder: (context, index) =>
                HabitListItem(habit: todayHabits[index], today: today),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: localizations.addHabitTitle,
        onPressed: () {
          if (!ref.read(canAddHabitProvider)) {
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
