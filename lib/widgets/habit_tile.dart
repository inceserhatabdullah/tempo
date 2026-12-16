import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/habit_menu_action.dart';
import 'package:tempo/l10n/app_localizations.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.title,
    required this.currentStreak,
    required this.isCompletedToday,
    required this.onCompletionToggled,
    required this.reminderTime,
    required this.onDeleteRequested,
  });

  final String title;
  final int currentStreak;
  final bool isCompletedToday;
  final VoidCallback onCompletionToggled;
  final TimeOfDay reminderTime;
  final VoidCallback onDeleteRequested;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: isCompletedToday,
        controlAffinity: ListTileControlAffinity.leading,
        secondary: PopupMenuButton<HabitMenuAction>(
          onSelected: (action) {
            switch (action) {
              case HabitMenuAction.delete:
                onDeleteRequested();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: HabitMenuAction.delete,
              child: Text(localizations.habitDelete),
            ),
          ],
        ),
        onChanged: (_) => onCompletionToggled(),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            decoration: isCompletedToday ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Row(
          children: [
            Text(localizations.habitStreakDays(currentStreak)),
            const SizedBox(width: 12),
            Icon(
              Icons.schedule,
              size: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(reminderTime.format(context)),
          ],
        ),
      ),
    );
  }
}
