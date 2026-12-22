import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/app_notification.dart';
import 'package:tempo/models/notification_candidate.dart';
import 'package:tempo/providers/database_providers.dart';
import 'package:uuid/uuid.dart';

/// Write-only commands for the in-app notification list.
class AppNotificationNotifier extends Notifier<void> {
  @override
  void build() {}

  /// Saves the candidates that are not in the list yet.
  /// Duplicates are ignored by the repository (unique type + source + day).
  Future<void> addDueNotifications(
    List<NotificationCandidate> candidates,
  ) async {
    final repository = ref.read(notificationRepositoryProvider);
    final createdAt = DateTime.now();

    for (final candidate in candidates) {
      await repository.insertIfAbsent(
        AppNotification(
          // The repository never creates ids, so the notifier does.
          id: const Uuid().v4(),
          type: candidate.type,
          sourceId: candidate.sourceId,
          dateKey: candidate.dateKey,
          createdAt: createdAt,
        ),
      );
    }
  }

  Future<void> markAsRead(String notificationId) {
    return ref
        .read(notificationRepositoryProvider)
        .markAsRead(notificationId, DateTime.now());
  }

  Future<void> markAllAsRead() {
    return ref
        .read(notificationRepositoryProvider)
        .markAllAsRead(DateTime.now());
  }
}
