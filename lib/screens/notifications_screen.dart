import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/enums/notification_type.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/widgets/habit_template_title.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final notificationsAsync = ref.watch(appNotificationsProvider);
    final notifier = ref.read(appNotificationNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.notificationsScreenTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: localizations.markAllAsRead,
            onPressed: notifier.markAllAsRead,
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(localizations.errorGeneric)),
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(child: Text(localizations.notificationsEmpty));
          }

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _NotificationListItem(notification: notifications[index]),
          );
        },
      ),
    );
  }
}

class _NotificationListItem extends ConsumerWidget {
  const _NotificationListItem({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);
    final isUnread = notification.readAt == null;

    // Each branch resolves the row text and where a tap should lead.
    // A null destination means the source can no longer be opened.
    final (String text, VoidCallback? openSource) = switch (notification.type) {
      NotificationType.habit => _resolveHabit(ref, localizations),
      NotificationType.plan => _resolvePlan(ref, localizations),
    };

    final createdAt = notification.createdAt;
    final timeLabel =
        '${materialLocalizations.formatShortDate(createdAt)} '
        '${materialLocalizations.formatTimeOfDay(TimeOfDay.fromDateTime(createdAt))}';

    return ListTile(
      leading: Icon(
        notification.type == NotificationType.habit
            ? Icons.check_circle_outline
            : Icons.event_outlined,
      ),
      title: Text(
        text,
        style: isUnread ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
      subtitle: Text(timeLabel),
      trailing: isUnread
          ? Icon(
              Icons.circle,
              size: 10,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      onTap: () {
        ref
            .read(appNotificationNotifierProvider.notifier)
            .markAsRead(notification.id);

        if (openSource == null) return;

        openSource();
        Navigator.of(context).pop();
      },
    );
  }

  (String, VoidCallback?) _resolveHabit(
    WidgetRef ref,
    AppLocalizations localizations,
  ) {
    final habits = ref.watch(allHabitsProvider).value ?? const [];
    final habit = habits
        .where((h) => h.id == notification.sourceId)
        .firstOrNull;
    if (habit == null) return (localizations.notificationSourceMissing, null);

    final text = localizations.notificationHabitText(
      localizations.habitTitle(habit),
    );
    // Archived habits keep their title but have no screen to open.
    if (habit.archivedAt != null) return (text, null);

    return (
      text,
      () {
        ref.read(selectedPastHabitDateProvider.notifier).showToday();
        ref.read(selectedMainTabProvider.notifier).select(MainTab.habit);
      },
    );
  }

  (String, VoidCallback?) _resolvePlan(
    WidgetRef ref,
    AppLocalizations localizations,
  ) {
    final plans =
        ref.watch(plansForDateProvider(notification.dateKey)).value ?? const [];
    final plan = plans.where((p) => p.id == notification.sourceId).firstOrNull;
    if (plan == null) return (localizations.notificationSourceMissing, null);

    return (
      localizations.notificationPlanText(plan.title),
      () {
        ref
            .read(selectedPlanDateProvider.notifier)
            .select(DateTime.parse(plan.dateKey));
        ref.read(selectedMainTabProvider.notifier).select(MainTab.plan);
      },
    );
  }
}
