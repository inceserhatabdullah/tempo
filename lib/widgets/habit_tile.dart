import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.title,
    required this.currentStreak,
    required this.isCompletedToday,
    required this.onCompletionToggled,
  });

  final String title;
  final int currentStreak;
  final bool isCompletedToday;
  final VoidCallback onCompletionToggled;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: isCompletedToday,
        onChanged: (_) => onCompletionToggled(),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            decoration: isCompletedToday ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(localizations.habitStreakDays(currentStreak)),
      ),
    );
  }
}
