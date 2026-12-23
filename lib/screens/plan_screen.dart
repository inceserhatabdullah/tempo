import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/notifiers/plan_notifiers.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';
import 'package:tempo/widgets/notification_bell_button.dart';
import 'package:tempo/widgets/plan_card.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final materialL10n = MaterialLocalizations.of(context);
    final selectedDate = ref.watch(selectedPlanDateProvider);
    final selectedPlanDateNotifier = ref.read(
      selectedPlanDateProvider.notifier,
    );

    final plansAsync = ref.watch(plansForDateProvider(dateKeyof(selectedDate)));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.planTitle),
        actions: [NotificationBellButton()],
      ),
      body: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => selectedPlanDateNotifier.shiftDays(-1),
                icon: const Icon(Icons.chevron_left),
                tooltip: l10n.planPreviousDay,
              ),

              Expanded(
                child: Text(
                  materialL10n.formatFullDate(selectedDate),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),

              IconButton(
                onPressed: () => selectedPlanDateNotifier.shiftDays(1),
                icon: const Icon(Icons.chevron_right),
                tooltip: l10n.planNextDay,
              ),
            ],
          ),

          Expanded(
            child: plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(l10n.errorGeneric)),
              data: (plans) => plans.isEmpty
                  ? Center(child: Text(l10n.planEmpty))
                  : ListView.builder(
                      itemCount: plans.length,
                      itemBuilder: (context, index) {
                        final plan = plans[index];
                        return PlanCard(
                          plan: plan,
                          onToggleDone: () => ref
                              .read(planProviderNotifier.notifier)
                              .setDone(
                                plan.id,
                                isDone: !plan.isDone,
                                updatedAt: DateTime.now(),
                              ),
                          onEdit: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => AddPlanSheet(
                              dateKey: plan.dateKey,
                              initialPlan: plan,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.planAdd,
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => AddPlanSheet(dateKey: dateKeyof(selectedDate)),
        ),
        heroTag: 'addPlanButton',
        child: const Icon(Icons.add),
      ),
    );
  }
}
