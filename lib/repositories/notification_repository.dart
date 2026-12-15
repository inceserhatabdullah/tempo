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

  /// Emits the number of unread notifications (used for the badge).
  Stream<int> watchUnreadCount() {
    final table = _database.appNotificationsTable;
    final unreadCount = table.id.count();

    final query = _database.selectOnly(table)
      ..addColumns([unreadCount])
      ..where(table.readAt.isNull());

    return query.map((row) => row.read(unreadCount) ?? 0).watchSingle();
  }

  /// Inserts a notification unless one already exists for the same
  /// (type, sourceId, dateKey). The unique key makes duplicates a no-op.
  Future<void> insertIfAbsent(AppNotification notification) async {
    await _database
        .into(_database.appNotificationsTable)
        .insert(notification.toCompanion(), mode: InsertMode.insertOrIgnore);
  }

  /// Marks one notification as read. Already-read notifications keep their
  /// original read time.
  Future<void> markAsRead(String notificationId, DateTime readAt) async {
    await (_database.update(_database.appNotificationsTable)..where(
          (table) => table.id.equals(notificationId) & table.readAt.isNull(),
        ))
        .write(AppNotificationsTableCompanion(readAt: Value(readAt)));
  }

  /// Marks every unread notification as read.
  Future<void> markAllAsRead(DateTime readAt) async {
    await (_database.update(_database.appNotificationsTable)
          ..where((table) => table.readAt.isNull()))
        .write(AppNotificationsTableCompanion(readAt: Value(readAt)));
  }
}
