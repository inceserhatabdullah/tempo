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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDone = plan.isDone;
    final startMinutes = plan.startMinutes;
    final reminderOffset = plan.reminderOffsetMinutes;

    String formatMinutes(int minutes) {
      return materialL10n.formatTimeOfDay(
        TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60),
      );
    }

    final note = plan.note?.trim();
    final hasNote = note != null && note.isNotEmpty;

    final scheduleLabel = startMinutes == null
        ? l10n.planAllDay
        : '${formatMinutes(startMinutes)} – '
              '${formatMinutes(startMinutes + plan.durationMinutes)}';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              // Completion indicator
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: isDone ? colors.primary : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(width: 12),

              // Plan information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),

                    if (hasNote) ...[
                      const SizedBox(height: 4),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _PlanInfo(
                          icon: startMinutes == null
                              ? Icons.wb_sunny_outlined
                              : Icons.access_time,
                          label: scheduleLabel,
                        ),

                        if (startMinutes != null)
                          _PlanInfo(
                            icon: Icons.timelapse,
                            label: l10n.planMinutes(plan.durationMinutes),
                          ),

                        if (startMinutes != null && reminderOffset != null)
                          _PlanInfo(
                            icon: Icons.notifications_none,
                            label: reminderOffset == 0
                                ? l10n.planReminderAtStart
                                : l10n.planMinutesBefore(reminderOffset),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Completion action
              IconButton(
                tooltip: isDone ? l10n.planMarkUndone : l10n.planMarkDone,
                visualDensity: VisualDensity.compact,
                onPressed: onToggleDone,
                icon: Icon(isDone ? Icons.check_circle : Icons.circle_outlined),
                color: isDone ? colors.primary : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanInfo extends StatelessWidget {
  const _PlanInfo({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
