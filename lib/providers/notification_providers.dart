import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/notifiers/app_notification_notifiers.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/services/due_notification_planner.dart';

final appNotificationNotifierProvider =
    NotifierProvider<AppNotificationNotifier, void>(
      AppNotificationNotifier.new,
    );

/// Adds reminders whose time has passed to the in-app notification list.
/// It does not depend on the system notification switch on purpose:
/// the list must also fill when system notifications are off.
final dueNotificationSyncProvider = FutureProvider<void>((ref) async {
  // Rebuild when the app returns to the foreground. Invalidating the plans
  // provider also refreshes the "today" it was built with.
  final lifecycleListener = AppLifecycleListener(
    onResume: () => ref.invalidate(upcomingPlansProvider),
  );
  ref.onDispose(lifecycleListener.dispose);

  final now = DateTime.now();
  final habits = ref.watch(activeHabitsProvider).value;
  final todayLogs = ref.watch(habitLogsForDateProvider(dateKeyof(now))).value;
  final plans = ref.watch(upcomingPlansProvider).value;

  // Wait until all streams have emitted.
  if (habits == null || todayLogs == null || plans == null) return;

  final candidates = const DueNotificationPlanner().plan(
    habits: habits,
    completedTodayHabitIds: {for (final log in todayLogs) log.habitId},
    plans: plans,
    now: now,
  );

  await ref
      .read(appNotificationNotifierProvider.notifier)
      .addDueNotifications(candidates);
});

final appNotificationsProvider = StreamProvider<List<AppNotification>>(
  (ref)  => ref.watch(notificationRepositoryProvider).watchNotifications(),
);

final unreadNotificationCountProvider = StreamProvider<int>(
  (ref) => ref.watch(notificationRepositoryProvider).watchUnreadCount(),
);

/// Removes notifications older than three days once per app session.
final expiredNotificationCleanupProvider = FutureProvider<void>((ref) async {
  await ref
      .read(appNotificationNotifierProvider.notifier)
      .cleanExpiredNotifications();
});
