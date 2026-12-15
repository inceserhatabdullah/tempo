import 'package:drift/drift.dart';

@DataClassName('AppNotificationRow')
class AppNotificationsTable extends Table {
  @override
  String get tableName => 'app_notifications';

  TextColumn get id => text()();

  /// Either 'habit' or 'plan'.
  TextColumn get type => text()();

  /// Id of the habit or plan that produced this notification.
  TextColumn get sourceId => text()();
  TextColumn get dateKey => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Null means unread. Message text is not stored; it is built in the
  /// active locale at display time.
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  /// Business rule: at most one notification per (type, source, day).
  @override
  List<Set<Column>> get uniqueKeys => [
    {type, sourceId, dateKey},
  ];
}
