import 'package:drift/drift.dart';
import 'package:tempo/database/mappers/app_notification_mapper.dart';
import 'package:tempo/models/app_notification.dart';

import '../database/app_database.dart';

class NotificationRepository {
  NotificationRepository(this._database);

  final AppDatabase _database;

  /// Emits all notifications, newest first, on every change.
  Stream<List<AppNotification>> watchNotifications() {
    final query = _database.select(_database.appNotificationsTable)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.toModel()).toList(),
    );
  }

  /// Emits the number of unread notifications.
  Stream<int> watchUnreadCount() {
    final table = _database.appNotificationsTable;
    final unreadCount = table.id.count();

    final query = _database.selectOnly(table)
      ..addColumns([unreadCount])
      ..where(table.readAt.isNull());

    return query.map((row) => row.read(unreadCount) ?? 0).watchSingle();
  }

  /// Inserts a notification unless one already exists for the same
  /// (type, sourceId, dateKey).
  Future<void> insertIfAbsent(AppNotification notification) async {
    await _database
        .into(_database.appNotificationsTable)
        .insert(notification.toCompanion(), mode: InsertMode.insertOrIgnore);
  }

  /// Marks one notification as read.
  Future<void> markAsRead(String notificationId) async {
    await (_database.update(_database.appNotificationsTable)..where(
          (table) => table.id.equals(notificationId) & table.readAt.isNull(),
        ))
        .write(AppNotificationsTableCompanion(readAt: Value(DateTime.now())));
  }

  /// Marks every unread notification as read and returns
  /// their previous states for possible undo.
  Future<List<AppNotification>> markAllAsRead() async {
    final table = _database.appNotificationsTable;

    final unreadRows = await (_database.select(
      table,
    )..where((table) => table.readAt.isNull())).get();

    if (unreadRows.isEmpty) return [];

    await (_database.update(table)..where((table) => table.readAt.isNull()))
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
          where: (table) => table.id.equals(notification.id),
        );
      }
    });
  }

  /// Deletes one notification and returns it for possible undo.
  Future<AppNotification?> deleteNotification(String notificationId) async {
    final table = _database.appNotificationsTable;

    final row = await (_database.select(
      table,
    )..where((table) => table.id.equals(notificationId))).getSingleOrNull();

    if (row == null) return null;

    await (_database.delete(
      table,
    )..where((table) => table.id.equals(notificationId))).go();

    return row.toModel();
  }

  /// Restores a previously deleted notification.
  Future<void> restoreNotification(AppNotification notification) async {
    await _database
        .into(_database.appNotificationsTable)
        .insert(notification.toCompanion(), mode: InsertMode.insertOrReplace);
  }

  /// Deletes all notifications and returns them for possible undo.
  Future<List<AppNotification>> deleteAllNotifications() async {
    final table = _database.appNotificationsTable;
    final rows = await _database.select(table).get();

    await _database.delete(table).go();

    return rows.map((row) => row.toModel()).toList();
  }

  /// Restores a list of previously deleted notifications.
  Future<void> restoreNotifications(List<AppNotification> notifications) async {
    if (notifications.isEmpty) return;

    await _database.batch((batch) {
      batch.insertAll(
        _database.appNotificationsTable,
        notifications
            .map((notification) => notification.toCompanion())
            .toList(),
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  /// Permanently removes notifications older than the given duration.
  Future<void> deleteExpiredNotifications({
    Duration maxAge = const Duration(days: 3),
  }) async {
    final cutoff = DateTime.now().subtract(maxAge);

    await (_database.delete(
      _database.appNotificationsTable,
    )..where((table) => table.createdAt.isSmallerThanValue(cutoff))).go();
  }
}
