import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';

class PlanDetailScreen extends ConsumerWidget {
  const PlanDetailScreen({super.key, required this.plan});

  final PlanItem plan;

  String _formatTime(MaterialLocalizations localizations, int minutes) {
    return localizations.formatTimeOfDay(
      TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60),
    );
  }

  Future<void> _openEditSheet(
    BuildContext context,
    PlanItem currentPlan,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          AddPlanSheet(dateKey: currentPlan.dateKey, initialPlan: currentPlan),
    );
  }

  Future<void> _deletePlan(
    BuildContext context,
    WidgetRef ref,
    PlanItem currentPlan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.planDelete),
          content: Text(l10n.planDeleteConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(materialL10n.cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.planDelete),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final notifier = ref.read(planProviderNotifier.notifier);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await notifier.removePlan(currentPlan.id);

      if (!context.mounted) return;

      navigator.pop();

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.planDeleted),
          action: SnackBarAction(
            label: l10n.planUndo,
            onPressed: () async {
              try {
                await notifier.restorePlan(currentPlan);
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.errorGeneric)),
                );
              }
            },
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final plansAsync = ref.watch(plansForDateProvider(plan.dateKey));

    return plansAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.planTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.planTitle)),
        body: Center(child: Text(l10n.errorGeneric)),
      ),
      data: (plans) {
        final currentPlan = plans
            .where((item) => item.id == plan.id)
            .firstOrNull;

        if (currentPlan == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.planTitle)),
            body: Center(child: Text(l10n.errorGeneric)),
          );
        }

        final note = currentPlan.note?.trim();
        final hasNote = note != null && note.isNotEmpty;

        final startMinutes = currentPlan.startMinutes;
        final reminderOffset = currentPlan.reminderOffsetMinutes;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.planTitle),
            actions: [
              IconButton(
                tooltip: l10n.planDelete,
                onPressed: () => _deletePlan(context, ref, currentPlan),
                icon: const Icon(Icons.delete_outline),
              ),
              IconButton(
                tooltip: l10n.planEdit,
                onPressed: () => _openEditSheet(context, currentPlan),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 12),

              Text(
                currentPlan.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: currentPlan.isDone
                      ? TextDecoration.lineThrough
                      : null,
                  color: currentPlan.isDone
                      ? colors.onSurfaceVariant
                      : colors.onSurface,
                ),
              ),

              const SizedBox(height: 24),

              _DetailSection(
                title: materialL10n.formatFullDate(
                  DateTime.parse(currentPlan.dateKey),
                ),
                icon: Icons.calendar_today_outlined,
              ),

              const SizedBox(height: 12),

              _DetailSection(
                title: startMinutes == null
                    ? l10n.planAllDay
                    : '${_formatTime(materialL10n, startMinutes)} – '
                          '${_formatTime(materialL10n, startMinutes + currentPlan.durationMinutes)}',
                subtitle: startMinutes == null
                    ? null
                    : l10n.planMinutes(currentPlan.durationMinutes),
                icon: Icons.access_time,
              ),

              if (startMinutes != null && reminderOffset != null) ...[
                const SizedBox(height: 12),
                _DetailSection(
                  title: reminderOffset == 0
                      ? l10n.planReminderAtStart
                      : l10n.planMinutesBefore(reminderOffset),
                  icon: Icons.notifications_none,
                ),
              ],

              if (hasNote) ...[
                const SizedBox(height: 28),
                Text(
                  l10n.planTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(note, style: theme.textTheme.bodyMedium),
                ),
              ],

              const SizedBox(height: 28),

              Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: currentPlan.isDone
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: currentPlan.isDone
                        ? colors.primary.withValues(alpha: 0.25)
                        : colors.outlineVariant,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    try {
                      await ref
                          .read(planProviderNotifier.notifier)
                          .setDone(
                            currentPlan.id,
                            isDone: !currentPlan.isDone,
                            updatedAt: DateTime.now(),
                          );
                    } catch (_) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.errorGeneric)),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          currentPlan.isDone
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: currentPlan.isDone
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            currentPlan.isDone
                                ? l10n.planMarkUndone
                                : l10n.planMarkDone,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
