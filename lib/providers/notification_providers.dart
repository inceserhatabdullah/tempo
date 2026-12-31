import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/notifiers/app_notification_notifiers.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:tempo/providers/habit_providers.dart';
import 'package:tempo/providers/plan_providers.dart';
import 'package:tempo/services/due_notification_planner.dart';
import 'package:tempo/services/notification_service.dart';

/// Overridden in main() with an initialized service.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError('notificationServiceProvider'),
);

final appNotificationNotifierProvider =
    NotifierProvider<AppNotificationNotifier, void>(
      AppNotificationNotifier.new,
    );

final dueNotificationSyncProvider = FutureProvider<void>((ref) async {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );

  final lifecycleListener = AppLifecycleListener(
    onResume: () => ref.invalidateSelf(),
  );

  ref.onDispose(() {
    timer.cancel();
    lifecycleListener.dispose();
  });

  final now = DateTime.now();
  final todayKey = dateKeyof(now);

  // Wait for the database-backed providers to finish loading.
  final habits = await ref.watch(activeHabitsProvider.future);
  final todayLogs = await ref.watch(habitLogsForDateProvider(todayKey).future);
  final plans = await ref.watch(upcomingPlansProvider.future);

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
  (ref) => ref.watch(notificationRepositoryProvider).watchNotifications(),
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
