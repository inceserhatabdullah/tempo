class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.targetDays,
    required this.reminderMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.templateKey,
    this.reminderEnabled = true,
    this.archivedAt,
  });

  final String id;
  final String title;
  final String? description;
  final String? templateKey;
  final List<int> targetDays;
  final int reminderMinutes;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;

  bool get isArchived => archivedAt != null;
  bool isActiveOn(DateTime dateTime) => targetDays.contains(dateTime.weekday);
  Habit copyWith({String? title, int? reminderMinutes, DateTime? updatedAt}) {
    return Habit(
      id: id,
      title: title ?? this.title,
      targetDays: targetDays,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
