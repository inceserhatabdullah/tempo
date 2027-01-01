import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';
import 'package:tempo/widgets/monthly_calendar.dart';
import 'package:tempo/widgets/plan_card.dart';
import 'package:tempo/widgets/weekly_calendart.dart';

class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  bool _showMonthlyCalendar = false;

  void _showTimedUndoSnackBar({
    required BuildContext context,
    required String message,
    required String undoLabel,
    required VoidCallback onUndo,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.clearSnackBars();

    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      ),
    );

    Timer(const Duration(seconds: 2), () {
      controller.close();
    });
  }

  Future<void> _deletePlan(
    BuildContext context,
    WidgetRef ref,
    PlanItem currentPlan,
    AppLocalizations l10n,
  ) async {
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

    try {
      await notifier.removePlan(currentPlan.id);

      if (!context.mounted) return;

      _showTimedUndoSnackBar(
        context: context,
        message: l10n.planDeleted,
        undoLabel: l10n.planUndo,
        onUndo: () {
          unawaited(notifier.restorePlan(currentPlan));
        },
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final selectedDate = ref.watch(selectedPlanDateProvider);
    final dateNotifier = ref.read(selectedPlanDateProvider.notifier);
    final selectedDateKey = dateKeyof(selectedDate);

    final plansAsync = ref.watch(plansForDateProvider(selectedDateKey));

    final monthStart = DateTime(selectedDate.year, selectedDate.month, 1);
    final monthEnd = DateTime(selectedDate.year, selectedDate.month + 1, 0);

    final monthPlansAsync = ref.watch(
      plansForMonthProvider((
        fromDateKey: dateKeyof(monthStart),
        toDateKey: dateKeyof(monthEnd),
      )),
    );

    final monthPlans = monthPlansAsync.value ?? const <PlanItem>[];

    final statusByDate = <String, CalendarDayStatus>{};

    for (final plan in monthPlans) {
      final hasIncompletePlan =
          statusByDate[plan.dateKey] == CalendarDayStatus.partial;

      statusByDate[plan.dateKey] = !plan.isDone || hasIncompletePlan
          ? CalendarDayStatus.partial
          : CalendarDayStatus.completed;
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm + AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.lg + AppSpacing.xs / 2,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm + AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm + AppSpacing.xs,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.planWeeklyView),
                        selected: !_showMonthlyCalendar,
                        onSelected: (_) {
                          setState(() => _showMonthlyCalendar = false);
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: Text(l10n.planMonthlyView),
                        selected: _showMonthlyCalendar,
                        onSelected: (_) {
                          setState(() => _showMonthlyCalendar = true);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (!_showMonthlyCalendar)
                    WeeklyCalendar(
                      selectedDate: selectedDate,
                      statusByDate: statusByDate,
                      showWeekNavigation: true,
                      allowFutureSelection: true,
                      onDateSelected: dateNotifier.select,
                      onWeekChanged: (offset) {
                        dateNotifier.select(
                          selectedDate.add(Duration(days: offset * 7)),
                        );
                      },
                    )
                  else
                    MonthlyCalendar(
                      month: DateTime(selectedDate.year, selectedDate.month),
                      selectedDate: selectedDate,
                      statusByDate: statusByDate,
                      onMonthChanged: (month) {
                        final daysInMonth = DateTime(
                          month.year,
                          month.month + 1,
                          0,
                        ).day;

                        final day = selectedDate.day > daysInMonth
                            ? daysInMonth
                            : selectedDate.day;

                        dateNotifier.select(
                          DateTime(month.year, month.month, day),
                        );
                      },
                      onDateSelected: dateNotifier.select,
                    ),
                ],
              ),
            ),
          ),
          Divider(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
          Expanded(
            child: plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text(
                  l10n.errorGeneric,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.error,
                  ),
                ),
              ),
              data: (plans) {
                if (plans.isEmpty) {
                  return _buildEmptyState(context, l10n);
                }

                final sortedPlans = plans.asMap().entries.toList()
                  ..sort((a, b) {
                    final aStart = a.value.startMinutes;
                    final bStart = b.value.startMinutes;

                    if (aStart == null && bStart != null) return -1;
                    if (aStart != null && bStart == null) return 1;

                    if (aStart != null && bStart != null) {
                      final comparison = aStart.compareTo(bStart);
                      if (comparison != 0) return comparison;
                    }

                    return a.key.compareTo(b.key);
                  });

                final orderedPlans = sortedPlans
                    .map((entry) => entry.value)
                    .toList();

                final allDayPlans = orderedPlans
                    .where((plan) => plan.startMinutes == null)
                    .toList();

                final timedPlans = orderedPlans
                    .where((plan) => plan.startMinutes != null)
                    .toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    120,
                  ),
                  children: [
                    for (
                      int index = 0;
                      index < allDayPlans.length;
                      index++
                    ) ...[
                      _SlidablePlanCard(
                        plan: allDayPlans[index],
                        isAllDay: true,
                        onToggleDone: () =>
                            _togglePlan(context, ref, allDayPlans[index], l10n),
                        onEdit: () =>
                            _openEditDialog(context, allDayPlans[index]),
                        onDelete: () =>
                            _deletePlan(context, ref, allDayPlans[index], l10n),
                      ),
                      if (index != allDayPlans.length - 1 ||
                          timedPlans.isNotEmpty)
                        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                    ],
                    for (int index = 0; index < timedPlans.length; index++)
                      _buildTimelineItem(
                        context,
                        ref,
                        plan: timedPlans[index],
                        isLast: index == timedPlans.length - 1,
                        l10n: l10n,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    WidgetRef ref, {
    required PlanItem plan,
    required bool isLast,
    required AppLocalizations l10n,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final materialL10n = MaterialLocalizations.of(context);

    final startMinutes = plan.startMinutes!;

    final time = materialL10n.formatTimeOfDay(
      TimeOfDay(hour: (startMinutes ~/ 60) % 24, minute: startMinutes % 60),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 62,
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm + AppSpacing.xs + 2,
              ),
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 20,
            child: SizedBox(
              height: 44,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (!isLast)
                    Positioned(
                      left: 8,
                      top: 21,
                      bottom: -14,
                      child: Container(
                        width: 2,
                        color: colors.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  Positioned(
                    left: 3,
                    top: 15,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primary,
                        border: Border.all(color: colors.surface, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _SlidablePlanCard(
              plan: plan,
              onToggleDone: () => _togglePlan(context, ref, plan, l10n),
              onEdit: () => _openEditDialog(context, plan),
              onDelete: () => _deletePlan(context, ref, plan, l10n),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          l10n.planEmptyMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _togglePlan(
    BuildContext context,
    WidgetRef ref,
    PlanItem plan,
    AppLocalizations l10n,
  ) async {
    try {
      await ref
          .read(planProviderNotifier.notifier)
          .setDone(plan.id, isDone: !plan.isDone, updatedAt: DateTime.now());
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  void _openEditDialog(BuildContext context, PlanItem plan) {
    final screenSize = MediaQuery.sizeOf(context);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: SizedBox(
            width: 440,
            height: screenSize.height * 0.78,
            child: AddPlanSheet(dateKey: plan.dateKey, initialPlan: plan),
          ),
        );
      },
    );
  }
}

class _SlidablePlanCard extends StatelessWidget {
  const _SlidablePlanCard({
    required this.plan,
    required this.onToggleDone,
    required this.onEdit,
    required this.onDelete,
    this.isAllDay = false,
  });

  final PlanItem plan;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isAllDay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Slidable(
      key: ValueKey(plan.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.30,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            icon: Icons.delete_outline_rounded,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ],
      ),
      child: PlanCard(
        plan: plan,
        isAllDay: isAllDay,
        onToggleDone: onToggleDone,
        onEdit: onEdit,
      ),
    );
  }
}
