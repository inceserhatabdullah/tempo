import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/notification_type.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/theme/app_radius.dart';
import 'package:tempo/theme/app_spacing.dart';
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

    _showUndoSnackBar(
      message: localizations.notificationMarkedAllAsRead,
      undoLabel: localizations.notificationUndo,
      onUndo: () {
        unawaited(notifier.undoMarkAllAsRead(previousStates));
      },
    );
  }

  void _showUndoSnackBar({
    required String message,
    required String undoLabel,
    required VoidCallback onUndo,
  }) {
    _showTimedUndoSnackBar(
      context: context,
      message: message,
      undoLabel: undoLabel,
      onUndo: onUndo,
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

    if (confirmed != true || !mounted) return;

    final deletedNotifications = await notifier.deleteAllNotifications();

    if (!mounted || deletedNotifications.isEmpty) return;

    _showUndoSnackBar(
      message: localizations.notificationAllDeleted,
      undoLabel: localizations.notificationUndo,
      onUndo: () {
        unawaited(notifier.undoDeleteAll(deletedNotifications));
      },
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl + AppSpacing.xs * 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildHeader(context, notificationsAsync, localizations, colors),
          Divider(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
          Expanded(
            child: notificationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: Text(localizations.errorGeneric)),
              data: (notifications) {
                if (notifications.isEmpty) {
                  return _buildEmptyState(context, localizations, colors);
                }

                return _buildNotificationContent(
                  context,
                  notifications,
                  localizations,
                  theme,
                  colors,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AsyncValue<List<AppNotification>> notificationsAsync,
    AppLocalizations localizations,
    ColorScheme colors,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs / 2,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
            style: IconButton.styleFrom(
              backgroundColor: colors.surfaceContainerLow,
              foregroundColor: colors.onSurface,
              fixedSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppRadius.md + AppSpacing.xs / 2,
                ),
              ),
            ),
            icon: const Icon(Icons.close_rounded),
          ),
          const Spacer(),
          notificationsAsync.maybeWhen(
            data: (notifications) {
              if (notifications.isEmpty) {
                return const SizedBox.shrink();
              }

              final hasUnread = notifications.any(
                (notification) => notification.readAt == null,
              );

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasUnread)
                    IconButton(
                      tooltip: localizations.markAllAsRead,
                      onPressed: _markAllAsRead,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        fixedSize: const Size(44, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadius.md + AppSpacing.xs / 2,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.done_all_rounded, size: 21),
                    ),
                  if (hasUnread) const SizedBox(width: AppSpacing.sm),
                  PopupMenuButton<String>(
                    tooltip: localizations.notificationDeleteAll,
                    icon: const Icon(Icons.more_horiz_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceContainerLow,
                      foregroundColor: colors.onSurface,
                      fixedSize: const Size(44, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppRadius.md + AppSpacing.xs / 2,
                        ),
                      ),
                    ),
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
                              Icons.delete_sweep_outlined,
                              color: colors.error,
                              size: 21,
                            ),
                            const SizedBox(width: AppSpacing.md),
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
    );
  }

  Widget _buildNotificationContent(
    BuildContext context,
    List<AppNotification> notifications,
    AppLocalizations localizations,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final unreadCount = notifications
        .where((notification) => notification.readAt == null)
        .length;

    final filteredNotifications = _showUnreadOnly
        ? notifications
              .where((notification) => notification.readAt == null)
              .toList()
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

      if (date.isAtSameMomentAs(today)) {
        groups['today']!.add(notification);
      } else if (date.isAtSameMomentAs(yesterday)) {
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md + AppSpacing.xs / 2,
            AppSpacing.lg,
            AppSpacing.sm + AppSpacing.xs / 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildFilter(
                  label: localizations.notificationFilterAll,
                  icon: Icons.notifications_none_rounded,
                  selected: !_showUnreadOnly,
                  onTap: () {
                    setState(() => _showUnreadOnly = false);
                  },
                  colors: colors,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildFilter(
                  label:
                      '${localizations.notificationFilterUnread} ($unreadCount)',
                  icon: Icons.mark_email_unread_outlined,
                  selected: _showUnreadOnly,
                  onTap: () {
                    setState(() => _showUnreadOnly = true);
                  },
                  colors: colors,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg + AppSpacing.xs / 2,
            0,
            AppSpacing.lg + AppSpacing.xs / 2,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Text(
                localizations.notificationAllCount(
                  filteredNotifications.length,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredNotifications.isEmpty
              ? _buildEmptyState(
                  context,
                  localizations,
                  colors,
                  unreadOnly: true,
                )
              : SlidableAutoCloseBehavior(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    children: [
                      for (final groupKey in groups.keys)
                        if (groups[groupKey]!.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.lg,
                              bottom: AppSpacing.sm + AppSpacing.xs / 2,
                              left: AppSpacing.xs / 2,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  groupTitles[groupKey]!,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Divider(
                                    color: colors.outlineVariant.withValues(
                                      alpha: 0.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...groups[groupKey]!.map(
                            (notification) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm + AppSpacing.xs / 4,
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
                          top: AppSpacing.lg + AppSpacing.xs / 2,
                          bottom: AppSpacing.sm,
                        ),
                        child: Center(
                          child: Text(
                            localizations.notificationRetentionInfo,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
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
  }

  Widget _buildFilter({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    required ColorScheme colors,
  }) {
    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md + AppSpacing.xs / 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md + AppSpacing.xs / 2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.xs / 2,
            vertical: AppSpacing.sm + AppSpacing.xs - 1,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              AppRadius.md + AppSpacing.xs / 2,
            ),
            border: Border.all(
              color: selected
                  ? colors.primary.withValues(alpha: 0.25)
                  : colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs + AppSpacing.xs * 0.75),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations localizations,
    ColorScheme colors, {
    bool unreadOnly = false,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                unreadOnly
                    ? Icons.mark_email_read_outlined
                    : Icons.notifications_none_rounded,
                size: 34,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.lg + AppSpacing.xs / 2),
            Text(
              localizations.notificationsEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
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

    final text = switch (notification.type) {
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
        extentRatio: 0.65,
        children: [
          SlidableAction(
            onPressed: (_) async {
              await notifier.setReadState(notification.id, isRead: isUnread);
            },
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            icon: isUnread
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            borderRadius: BorderRadius.circular(
              AppRadius.md + AppSpacing.xs / 2,
            ),
          ),
          SlidableAction(
            onPressed: (_) async {
              final deleted = await notifier.deleteNotification(
                notification.id,
              );

              if (!context.mounted || deleted == null) return;

              _showTimedUndoSnackBar(
                context: context,
                message: localizations.notificationDeleted,
                undoLabel: localizations.notificationUndo,
                onUndo: () {
                  unawaited(notifier.undoDelete(deleted));
                },
              );
            },
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            icon: Icons.delete_outline_rounded,
            borderRadius: BorderRadius.circular(
              AppRadius.md + AppSpacing.xs / 2,
            ),
          ),
        ],
      ),
      child: Material(
        color: isUnread
            ? colors.primaryContainer.withValues(alpha: 0.38)
            : colors.surfaceContainerLow.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg + AppSpacing.xs / 4),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + AppSpacing.xs / 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              AppRadius.lg + AppSpacing.xs / 4,
            ),
            border: Border.all(
              color: isUnread
                  ? colors.primary.withValues(alpha: 0.25)
                  : colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(
                    AppRadius.md + AppSpacing.xs * 0.75,
                  ),
                ),
                child: Icon(
                  isHabit
                      ? Icons.track_changes_rounded
                      : Icons.calendar_month_rounded,
                  size: 23,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: AppSpacing.md + AppSpacing.xs / 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isUnread
                            ? FontWeight.w700
                            : FontWeight.w500,
                        height: 1.4,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + AppSpacing.xs / 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs + 1),
                        Flexible(
                          child: Text(
                            '${materialLocalizations.formatShortDate(createdAt)} · $timeLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isUnread) ...[
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.25),
                        blurRadius: 5,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _resolveHabit(WidgetRef ref, AppLocalizations localizations) {
    final habits = ref.watch(allHabitsProvider).value ?? const [];
    final habit = habits
        .where((habit) => habit.id == notification.sourceId)
        .firstOrNull;

    if (habit == null) {
      return localizations.notificationSourceMissing;
    }

    return localizations.notificationHabitText(localizations.habitTitle(habit));
  }

  String _resolvePlan(WidgetRef ref, AppLocalizations localizations) {
    final plans =
        ref.watch(plansForDateProvider(notification.dateKey)).value ?? const [];

    final plan = plans
        .where((plan) => plan.id == notification.sourceId)
        .firstOrNull;

    if (plan == null) {
      return localizations.notificationSourceMissing;
    }

    return localizations.notificationPlanText(plan.title);
  }
}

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
