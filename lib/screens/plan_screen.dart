import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/calendar_day_status.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';
import 'package:tempo/widgets/monthly_calendar.dart';
import 'package:tempo/widgets/notification_bell_button.dart';
import 'package:tempo/widgets/plan_card.dart';
import 'package:tempo/widgets/plan_quick_view.sheet.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);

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

    final monthPlans = monthPlansAsync.value ?? const [];

    final planStatusByDate = <String, CalendarDayStatus>{};

    for (final plan in monthPlans) {
      final hasIncompletePlan =
          planStatusByDate[plan.dateKey] == CalendarDayStatus.partial;

      planStatusByDate[plan.dateKey] = !plan.isDone || hasIncompletePlan
          ? CalendarDayStatus.partial
          : CalendarDayStatus.completed;
    }

    return Scaffold(
      appBar: AppBar(actions: const [NotificationBellButton()]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MonthlyCalendar(
                  month: selectedDate,
                  selectedDate: selectedDate,
                  statusByDate: planStatusByDate,
                  onDateSelected: dateNotifier.select,
                  onMonthChanged: (month) {
                    dateNotifier.shiftMonths(
                      (month.year - selectedDate.year) * 12 +
                          month.month -
                          selectedDate.month,
                    );
                  },
                ),
              ),
            ),
          ),

          Divider(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    materialL10n.formatFullDate(selectedDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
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

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  itemCount: orderedPlans.length,
                  itemBuilder: (context, index) {
                    final plan = orderedPlans[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PlanCard(
                        plan: plan,
                        onToggleDone: () async {
                          try {
                            await ref
                                .read(planProviderNotifier.notifier)
                                .setDone(
                                  plan.id,
                                  isDone: !plan.isDone,
                                  updatedAt: DateTime.now(),
                                );
                          } catch (error) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.errorGeneric)),
                            );
                          }
                        },
                        onEdit: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            showDragHandle: false,
                            backgroundColor: colors.surface,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) => PlanQuickViewSheet(plan: plan),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.planAdd,
        heroTag: 'addPlanButton',
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        onPressed: () => _openPlanSheet(context, dateKey: selectedDateKey),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openPlanSheet(
    BuildContext context, {
    required String dateKey,
    PlanItem? initialPlan,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddPlanSheet(dateKey: dateKey, initialPlan: initialPlan),
    );
  }
}
