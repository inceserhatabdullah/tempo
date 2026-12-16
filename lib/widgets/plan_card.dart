import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    required this.onToggleDone,
    required this.onEdit,
  });

  final PlanItem plan;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final startMinutes = plan.startMinutes;
    final reminderOffset = plan.reminderOffsetMinutes;
    final note = plan.note;

    String formatMinutes(int minute) => materialL10n.formatTimeOfDay(
      TimeOfDay(hour: (minute ~/ 60) % 24, minute: minute % 60),
    );

    final scheduleLabel = startMinutes == null
        ? l10n.planAllDay
        : '${formatMinutes(startMinutes)} - ${formatMinutes(startMinutes + plan.durationMinutes)} . ${l10n.planMinutes(plan.durationMinutes)}';

    final isDone = plan.isDone;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onEdit,
        leading: SizedBox(
          width: 56,
          child: Center(
            child: startMinutes == null
                // All-day plans have no clock time, so an icon is shown instead.
                ? Icon(Icons.wb_sunny_outlined, color: mutedColor)
                : Text(
                    MaterialLocalizations.of(context).formatTimeOfDay(
                      TimeOfDay(
                        hour: startMinutes ~/ 60,
                        minute: startMinutes % 60,
                      ),
                    ),
                    style: textTheme.titleSmall,
                  ),
          ),
        ),
        title: Text(
          plan.title,
          style: isDone
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: mutedColor,
                )
              : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note != null) Text(note),

            Text(scheduleLabel),

            if (startMinutes != null && reminderOffset != null)
              Row(
                spacing: 4,
                children: [
                  const Icon(Icons.notifications_active_outlined, size: 16),
                  Text(
                    reminderOffset == 0
                        ? l10n.planReminderAtStart
                        : l10n.planMinutesBefore(reminderOffset),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
        trailing: IconButton(
          tooltip: isDone ? l10n.planMarkUndone : l10n.planMarkDone,
          icon: Icon(isDone ? Icons.check_circle : Icons.check_circle_outline),
          color: isDone ? Theme.of(context).colorScheme.primary : null,
          onPressed: onToggleDone,
        ),
      ),
    );
  }
}
