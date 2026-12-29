import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';

class PlanQuickViewSheet extends ConsumerWidget {
  const PlanQuickViewSheet({super.key, required this.plan});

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
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.planDelete),
        content: Text(l10n.planDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(materialL10n.cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(l10n.planDelete),
          ),
        ],
      ),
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

    return Material(
      color: colors.surface,
      child: plansAsync.when(
        loading: () => const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
        error: (_, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(l10n.errorGeneric)),
          ),
        ),
        data: (plans) {
          final currentPlan = plans
              .where((item) => item.id == plan.id)
              .firstOrNull;

          if (currentPlan == null) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(l10n.errorGeneric)),
              ),
            );
          }

          final startMinutes = currentPlan.startMinutes;
          final reminderOffset = currentPlan.reminderOffsetMinutes;
          final note = currentPlan.note?.trim();
          final hasNote = note != null && note.isNotEmpty;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.outlineVariant,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentPlan.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: currentPlan.isDone
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                              ),
                            ),
                            if (hasNote) ...[
                              const SizedBox(height: 6),
                              Text(
                                note,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: l10n.planEdit,
                        onPressed: () => _openEditSheet(context, currentPlan),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: l10n.planDelete,
                        onPressed: () => _deletePlan(context, ref, currentPlan),
                        style: IconButton.styleFrom(
                          foregroundColor: colors.error,
                        ),
                        icon: const Icon(Icons.delete_outline),
                      ),
                      IconButton(
                        tooltip: materialL10n.closeButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    title: materialL10n.formatFullDate(
                      DateTime.parse(currentPlan.dateKey),
                    ),
                  ),

                  const SizedBox(height: 18),

                  _InfoRow(
                    icon: Icons.access_time,
                    title: startMinutes == null
                        ? l10n.planAllDay
                        : '${_formatTime(materialL10n, startMinutes)} – '
                              '${_formatTime(materialL10n, startMinutes + currentPlan.durationMinutes)}',
                    subtitle: startMinutes == null
                        ? null
                        : l10n.planMinutes(currentPlan.durationMinutes),
                  ),

                  if (startMinutes != null && reminderOffset != null) ...[
                    const SizedBox(height: 18),
                    _InfoRow(
                      icon: Icons.notifications_none,
                      title: reminderOffset == 0
                          ? l10n.planReminderAtStart
                          : l10n.planMinutesBefore(reminderOffset),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colors.onSurfaceVariant, size: 21),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.bodyLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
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
    );
  }
}
