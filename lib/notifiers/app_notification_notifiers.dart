import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/models/notification_candidate.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:uuid/uuid.dart';

/// Write-only commands for the in-app notification list.
class AppNotificationNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> removeDismissedHabitNotification({
    required String habitId,
    required String dateKey,
  }) {
    return ref
        .read(notificationRepositoryProvider)
        .removeDismissedHabitNotification(habitId: habitId, dateKey: dateKey);
  }

  Future<void> setReadState(String notificationId, {required bool isRead}) {
    final repository = ref.read(notificationRepositoryProvider);
    return repository.setReadState(notificationId, isRead: isRead);
  }

  /// Saves candidates that are not already in the list.
  Future<void> addDueNotifications(
    List<NotificationCandidate> candidates,
  ) async {
    final repository = ref.read(notificationRepositoryProvider);
    final createdAt = DateTime.now();
    const uuid = Uuid();

    for (final candidate in candidates) {
      await repository.insertIfAbsent(
        AppNotification(
          id: uuid.v4(),
          type: candidate.type,
          sourceId: candidate.sourceId,
          dateKey: candidate.dateKey,
          createdAt: createdAt,
        ),
      );
    }
  }

  Future<void> markAsRead(String notificationId) {
    return ref.read(notificationRepositoryProvider).markAsRead(notificationId);
  }

  /// Marks all notifications as read and returns their previous states.
  Future<List<AppNotification>> markAllAsRead() {
    return ref.read(notificationRepositoryProvider).markAllAsRead();
  }

  /// Restores previous read states.
  Future<void> undoMarkAllAsRead(List<AppNotification> notifications) {
    return ref
        .read(notificationRepositoryProvider)
        .restoreReadStates(notifications);
  }

  /// Deletes one notification and returns it for undo.
  Future<AppNotification?> deleteNotification(String notificationId) {
    return ref
        .read(notificationRepositoryProvider)
        .deleteNotification(notificationId);
  }

  /// Restores one deleted notification.
  Future<void> undoDelete(AppNotification notification) {
    return ref
        .read(notificationRepositoryProvider)
        .restoreNotification(notification);
  }

  /// Deletes all notifications and returns them for undo.
  Future<List<AppNotification>> deleteAllNotifications() {
    return ref.read(notificationRepositoryProvider).deleteAllNotifications();
  }

  /// Restores all deleted notifications.
  Future<void> undoDeleteAll(List<AppNotification> notifications) {
    return ref
        .read(notificationRepositoryProvider)
        .restoreNotifications(notifications);
  }

  /// Removes notifications older than three days.
  Future<void> cleanExpiredNotifications() {
    return ref
        .read(notificationRepositoryProvider)
        .deleteExpiredNotifications();
  }
}
