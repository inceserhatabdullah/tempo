import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/plan_item.dart';
import 'package:tempo/notifiers/main_tab_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';
import 'package:tempo/widgets/notification_bell_button.dart';
import 'package:tempo/widgets/plan_card.dart';
import 'package:tempo/widgets/plan_quick_view.sheet.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final planStatusByDate = <String, bool>{};

    for (final plan in monthPlans) {
      final hasIncompletePlan = planStatusByDate[plan.dateKey] ?? false;

      planStatusByDate[plan.dateKey] = hasIncompletePlan || !plan.isDone;
    }

    return Scaffold(
      appBar: AppBar(actions: [NotificationBellButton()]),
      body: Column(
        children: [
          _buildMonthHeader(
            context: context,
            selectedDate: selectedDate,
            dateNotifier: dateNotifier,
            materialL10n: materialL10n,
          ),

          _buildWeekdayHeader(context, materialL10n),

          _buildCalendar(
            context: context,
            selectedDate: selectedDate,
            planStatusByDate: planStatusByDate,
            onDateSelected: dateNotifier.select,
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    materialL10n.formatFullDate(selectedDate),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(l10n.errorGeneric)),

              data: (plans) {
                final sortedPlans = plans.asMap().entries.toList()
                  ..sort((a, b) {
                    final aStart = a.value.startMinutes;
                    final bStart = b.value.startMinutes;

                    // Tüm gün süren planlar en üstte.
                    if (aStart == null && bStart != null) return -1;
                    if (aStart != null && bStart == null) return 1;

                    // Saatli planları başlangıç saatine göre sırala.
                    if (aStart != null && bStart != null) {
                      final comparison = aStart.compareTo(bStart);

                      if (comparison != 0) return comparison;
                    }

                    // Eşit saatlerde mevcut kayıt sırasını koru.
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
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surface,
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
        onPressed: () => _openPlanSheet(context, dateKey: selectedDateKey),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMonthHeader({
    required BuildContext context,
    required DateTime selectedDate,
    required SelectedPlanDateNotifier dateNotifier,
    required MaterialLocalizations materialL10n,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              materialL10n.formatMonthYear(selectedDate),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: materialL10n.previousMonthTooltip,
            onPressed: () => dateNotifier.shiftMonths(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: materialL10n.nextMonthTooltip,
            onPressed: () => dateNotifier.shiftMonths(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader(
    BuildContext context,
    MaterialLocalizations materialL10n,
  ) {
    final weekdays = materialL10n.narrowWeekdays;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: List.generate(7, (index) {
          // MaterialLocalizations haftayı pazar günüyle başlatır.
          // Takvimimiz pazartesi başlangıçlıdır.
          final weekday = weekdays[(index + 1) % 7];

          return Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  weekday,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCalendar({
    required BuildContext context,
    required DateTime selectedDate,
    required Map<String, bool> planStatusByDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    final theme = Theme.of(context);
    final today = DateTime.now();

    final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);

    final daysInMonth = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      0,
    ).day;

    // Pazartesi = 0, pazar = 6.
    final leadingDays = firstDay.weekday - 1;
    final totalCells = leadingDays + daysInMonth;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: totalCells,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final dayNumber = index - leadingDays + 1;

          if (dayNumber < 1 || dayNumber > daysInMonth) {
            return const SizedBox.shrink();
          }

          final date = DateTime(
            selectedDate.year,
            selectedDate.month,
            dayNumber,
          );

          final dateKey = dateKeyof(date);

          final isSelected = dateKeyof(selectedDate) == dateKey;
          final isToday = dateKeyof(today) == dateKey;
          final hasPlans = planStatusByDate.containsKey(dateKey);
          final hasIncompletePlans = planStatusByDate[dateKey] ?? false;

          final backgroundColor = isSelected
              ? theme.colorScheme.primary
              : Colors.transparent;

          final foregroundColor = isSelected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface;

          return Padding(
            padding: const EdgeInsets.all(2),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onDateSelected(date),
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSelected
                      ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$dayNumber',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foregroundColor,
                        fontWeight: isSelected || isToday
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: !hasPlans
                            ? Colors.transparent
                            : hasIncompletePlans
                            ? (isSelected
                                  ? theme.colorScheme.tertiary
                                  : theme.colorScheme.primary)
                            : (isSelected
                                  ? theme.colorScheme.onPrimary.withValues(
                                      alpha: 0.5,
                                    )
                                  : theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.4)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
      builder: (_) => AddPlanSheet(dateKey: dateKey, initialPlan: initialPlan),
    );
  }
}
