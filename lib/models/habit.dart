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
  Habit copyWith({
    String? title,
    String? description,
    String? templateKey,
    List<int>? targetDays,
    int? reminderMinutes,
    bool? reminderEnabled,
    DateTime? updatedAt,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      templateKey: templateKey ?? this.templateKey,
      targetDays: targetDays ?? this.targetDays,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: clearArchivedAt ? null : archivedAt ?? this.archivedAt,
    );
  }
}
