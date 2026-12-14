import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onToggleDone, required this.onEdit});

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

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onEdit,
        title: Text(
          plan.title,
          style: plan.isDone
              ? const TextStyle(decoration: TextDecoration.lineThrough)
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
        trailing: Checkbox(value: plan.isDone, onChanged: (_) => onToggleDone),
      ),
    );
  }
}
