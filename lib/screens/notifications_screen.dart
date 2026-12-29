import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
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

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _showUnreadOnly = false;

  Future<void> _markAllAsRead() async {
    final localizations = AppLocalizations.of(context);
    final notifier = ref.read(appNotificationNotifierProvider.notifier);

    final previousStates = await notifier.markAllAsRead();

    if (!mounted || previousStates.isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.notificationMarkedAllAsRead),
        action: SnackBarAction(
          label: localizations.notificationUndo,
          onPressed: () {
            unawaited(notifier.undoMarkAllAsRead(previousStates));
          },
        ),
      ),
    );
  }

  Future<void> _deleteAllNotifications() async {
    final localizations = AppLocalizations.of(context);
    final notifier = ref.read(appNotificationNotifierProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.notificationAllDeleteTitle),
        content: Text(localizations.notificationAllDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: Text(localizations.notificationDeleteAll),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final deletedNotifications = await notifier.deleteAllNotifications();

    if (!mounted || deletedNotifications.isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.notificationAllDeleted),
        action: SnackBarAction(
          label: localizations.notificationUndo,
          onPressed: () {
            unawaited(notifier.undoDeleteAll(deletedNotifications));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = AppLocalizations.of(context);
    final notificationsAsync = ref.watch(appNotificationsProvider);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
                const Spacer(),
                notificationsAsync.maybeWhen(
                  data: (notifications) {
                    if (notifications.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (notifications.any((n) => n.readAt == null))
                          IconButton(
                            icon: const Icon(Icons.done_all),
                            tooltip: localizations.markAllAsRead,
                            onPressed: _markAllAsRead,
                          ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'delete_all') {
                              _deleteAllNotifications();
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'delete_all',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: colors.error,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(localizations.notificationDeleteAll),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Bildirim listesi
          Expanded(
            child: notificationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: Text(localizations.errorGeneric)),
              data: (notifications) {
                if (notifications.isEmpty) {
                  return Center(child: Text(localizations.notificationsEmpty));
                }

                final unreadCount = notifications
                    .where((n) => n.readAt == null)
                    .length;

                final filteredNotifications = _showUnreadOnly
                    ? notifications.where((n) => n.readAt == null).toList()
                    : notifications;

                final today = DateUtils.dateOnly(DateTime.now());
                final yesterday = today.subtract(const Duration(days: 1));

                final groups = <String, List<AppNotification>>{
                  'today': [],
                  'yesterday': [],
                  'earlier': [],
                };

                for (final notification in filteredNotifications) {
                  final date = DateUtils.dateOnly(notification.createdAt);

                  if (date == today) {
                    groups['today']!.add(notification);
                  } else if (date == yesterday) {
                    groups['yesterday']!.add(notification);
                  } else {
                    groups['earlier']!.add(notification);
                  }
                }

                final groupTitles = {
                  'today': localizations.notificationToday,
                  'yesterday': localizations.notificationYesterday,
                  'earlier': localizations.notificationEarlier,
                };

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(localizations.notificationFilterAll),
                            selected: !_showUnreadOnly,
                            onSelected: (_) {
                              setState(() => _showUnreadOnly = false);
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(
                              '${localizations.notificationFilterUnread} ($unreadCount)',
                            ),
                            selected: _showUnreadOnly,
                            onSelected: (_) {
                              setState(() => _showUnreadOnly = true);
                            },
                          ),
                          const Spacer(),
                          Text(
                            localizations.notificationAllCount(
                              filteredNotifications.length,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredNotifications.isEmpty
                          ? Center(
                              child: Text(localizations.notificationsEmpty),
                            )
                          : SlidableAutoCloseBehavior(
                              child: ListView(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  12,
                                ),
                                children: [
                                  for (final groupKey in groups.keys)
                                    if (groups[groupKey]!.isNotEmpty) ...[
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 16,
                                          bottom: 8,
                                        ),
                                        child: Text(
                                          groupTitles[groupKey]!,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: colors.onSurface,
                                              ),
                                        ),
                                      ),
                                      ...groups[groupKey]!.map(
                                        (notification) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: _NotificationListItem(
                                            key: ValueKey(notification.id),
                                            notification: notification,
                                          ),
                                        ),
                                      ),
                                    ],
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 16,
                                      bottom: 8,
                                    ),
                                    child: Center(
                                      child: Text(
                                        localizations.notificationRetentionInfo,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
}

class _NotificationListItem extends ConsumerWidget {
  const _NotificationListItem({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isUnread = notification.readAt == null;
    final isHabit = notification.type == NotificationType.habit;

    final (String text, VoidCallback? openSource) = switch (notification.type) {
      NotificationType.habit => _resolveHabit(ref, localizations),
      NotificationType.plan => _resolvePlan(ref, localizations),
    };

    final createdAt = notification.createdAt;
    final timeLabel = materialLocalizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(createdAt),
    );

    final iconColor = isHabit ? colors.primary : colors.tertiary;
    final notifier = ref.read(appNotificationNotifierProvider.notifier);

    return Slidable(
      key: ValueKey(notification.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.28,
        children: [
          SlidableAction(
            onPressed: (_) async {
              final deleted = await notifier.deleteNotification(
                notification.id,
              );

              if (!context.mounted || deleted == null) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations.notificationDeleted),
                  action: SnackBarAction(
                    label: localizations.notificationUndo,
                    onPressed: () {
                      unawaited(notifier.undoDelete(deleted));
                    },
                  ),
                ),
              );
            },
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            icon: Icons.delete_outline,
            label: localizations.notificationDelete,
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: Material(
        color: isUnread ? colors.surfaceContainerLow : colors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            notifier.markAsRead(notification.id);

            if (openSource == null) return;

            openSource();
            Navigator.of(context).pop();
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnread
                    ? colors.primary.withValues(alpha: 0.18)
                    : colors.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isHabit ? Icons.spa_outlined : Icons.event_note_outlined,
                    size: 22,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w600
                              : FontWeight.w400,
                          height: 1.4,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${materialLocalizations.formatShortDate(createdAt)} · $timeLabel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isUnread) ...[
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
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

    if (habit == null) {
      return (localizations.notificationSourceMissing, null);
    }

    final text = localizations.notificationHabitText(
      localizations.habitTitle(habit),
    );

    if (habit.archivedAt != null) return (text, null);

    return (
      text,
      () {
        ref
            .read(selectedPastHabitDateProvider.notifier)
            .select(DateTime.parse(notification.dateKey));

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

    if (plan == null) {
      return (localizations.notificationSourceMissing, null);
    }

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
