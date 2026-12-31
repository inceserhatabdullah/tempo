import 'package:drift/drift.dart';
import 'package:tempo/database/mappers/app_notification_mapper.dart';
import 'package:tempo/enums/notification_type.dart';
import 'package:tempo/models/app_notification.dart';

import '../database/app_database.dart';

class NotificationRepository {
  NotificationRepository(this._database);

  final AppDatabase _database;

  /// Emits visible notifications, newest first, on every change.
  Stream<List<AppNotification>> watchNotifications() {
    final table = _database.appNotificationsTable;

    final query = _database.select(table)
      ..where((table) => table.dismissedAt.isNull())
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  /// Emits the number of visible unread notifications.
  Stream<int> watchUnreadCount() {
    final table = _database.appNotificationsTable;
    final unreadCount = table.id.count();

    final query = _database.selectOnly(table)
      ..addColumns([unreadCount])
      ..where(table.readAt.isNull() & table.dismissedAt.isNull());

    return query.map((row) => row.read(unreadCount) ?? 0).watchSingle();
  }

  /// Inserts a notification unless one already exists for the same
  /// (type, sourceId, dateKey).
  ///
  /// Dismissed notifications remain in the database, so this prevents
  /// the periodic sync from recreating them.
  Future<void> insertIfAbsent(AppNotification notification) async {
    await _database
        .into(_database.appNotificationsTable)
        .insert(notification.toCompanion(), mode: InsertMode.insertOrIgnore);
  }

  /// Marks one visible notification as read.
  Future<void> markAsRead(String notificationId) async {
    final table = _database.appNotificationsTable;

    await (_database.update(table)..where(
          (table) =>
              table.id.equals(notificationId) &
              table.readAt.isNull() &
              table.dismissedAt.isNull(),
        ))
        .write(AppNotificationsTableCompanion(readAt: Value(DateTime.now())));
  }

  /// Marks every visible unread notification as read and returns
  /// their previous states for possible undo.
  Future<List<AppNotification>> markAllAsRead() async {
    final table = _database.appNotificationsTable;

    final unreadRows =
        await (_database.select(table)..where(
              (table) => table.readAt.isNull() & table.dismissedAt.isNull(),
            ))
            .get();

    if (unreadRows.isEmpty) return [];

    await (_database.update(
          table,
        )..where((table) => table.readAt.isNull() & table.dismissedAt.isNull()))
        .write(AppNotificationsTableCompanion(readAt: Value(DateTime.now())));

    return unreadRows.map((row) => row.toModel()).toList();
  }

  /// Restores the previous read states of notifications.
  Future<void> restoreReadStates(List<AppNotification> notifications) async {
    if (notifications.isEmpty) return;

    await _database.batch((batch) {
      for (final notification in notifications) {
        batch.update(
          _database.appNotificationsTable,
          AppNotificationsTableCompanion(readAt: Value(notification.readAt)),
          where: (table) =>
              table.id.equals(notification.id) & table.dismissedAt.isNull(),
        );
      }
    });
  }

  /// Removes a dismissed habit notification for a specific date.
  ///
  /// This allows the due notification planner to create a fresh
  /// notification after the habit reminder settings change.
  Future<void> removeDismissedHabitNotification({
    required String habitId,
    required String dateKey,
  }) async {
    final table = _database.appNotificationsTable;

    await (_database.delete(table)..where(
          (table) =>
              table.type.equals(NotificationType.habit.name) &
              table.sourceId.equals(habitId) &
              table.dateKey.equals(dateKey) &
              table.dismissedAt.isNotNull(),
        ))
        .go();
  }

  /// Updates the read state of one visible notification.
  Future<void> setReadState(
    String notificationId, {
    required bool isRead,
  }) async {
    final table = _database.appNotificationsTable;

    await (_database.update(table)..where(
          (table) =>
              table.id.equals(notificationId) & table.dismissedAt.isNull(),
        ))
        .write(
          AppNotificationsTableCompanion(
            readAt: Value(isRead ? DateTime.now() : null),
          ),
        );
  }

  /// Dismisses one notification and returns its previous state for undo.
  Future<AppNotification?> deleteNotification(String notificationId) async {
    final table = _database.appNotificationsTable;

    final row =
        await (_database.select(table)..where(
              (table) =>
                  table.id.equals(notificationId) & table.dismissedAt.isNull(),
            ))
            .getSingleOrNull();

    if (row == null) return null;

    await (_database.update(
      table,
    )..where((table) => table.id.equals(notificationId))).write(
      AppNotificationsTableCompanion(dismissedAt: Value(DateTime.now())),
    );

    return row.toModel();
  }

  /// Restores a previously dismissed notification.
  Future<void> restoreNotification(AppNotification notification) async {
    final table = _database.appNotificationsTable;

    final updatedRows =
        await (_database.update(
          table,
        )..where((table) => table.id.equals(notification.id))).write(
          const AppNotificationsTableCompanion(dismissedAt: Value(null)),
        );

    // Fallback in case the original row no longer exists.
    if (updatedRows == 0) {
      await _database
          .into(table)
          .insert(notification.toCompanion(), mode: InsertMode.insertOrIgnore);
    }
  }

  /// Dismisses all visible notifications and returns their previous
  /// states for possible undo.
  Future<List<AppNotification>> deleteAllNotifications() async {
    final table = _database.appNotificationsTable;

    final rows = await (_database.select(
      table,
    )..where((table) => table.dismissedAt.isNull())).get();

    if (rows.isEmpty) return [];

    await (_database.update(
      table,
    )..where((table) => table.dismissedAt.isNull())).write(
      AppNotificationsTableCompanion(dismissedAt: Value(DateTime.now())),
    );

    return rows.map((row) => row.toModel()).toList();
  }

  /// Restores a list of previously dismissed notifications.
  Future<void> restoreNotifications(List<AppNotification> notifications) async {
    if (notifications.isEmpty) return;

    final table = _database.appNotificationsTable;

    await _database.transaction(() async {
      for (final notification in notifications) {
        final updatedRows =
            await (_database.update(
              table,
            )..where((table) => table.id.equals(notification.id))).write(
              const AppNotificationsTableCompanion(dismissedAt: Value(null)),
            );

        // Fallback in case the original row no longer exists.
        if (updatedRows == 0) {
          await _database
              .into(table)
              .insert(
                notification.toCompanion(),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
  }

  /// Permanently removes notifications older than the given duration.
  ///
  /// This also removes dismissed notifications.
  Future<void> deleteExpiredNotifications({
    Duration maxAge = const Duration(days: 3),
  }) async {
    final cutoff = DateTime.now().subtract(maxAge);

    await (_database.delete(
      _database.appNotificationsTable,
    )..where((table) => table.createdAt.isSmallerThanValue(cutoff))).go();
  }
}
