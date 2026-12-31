class PlanItem {
  const PlanItem({
    required this.id,
    required this.title,
    required this.dateKey,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.startMinutes,
    this.durationMinutes = 30,
    this.reminderOffsetMinutes,
    this.isDone = false,
  }) : assert(durationMinutes > 0),
       assert(
         startMinutes == null || (startMinutes >= 0 && startMinutes < 1440),
       ),
       assert(reminderOffsetMinutes == null || reminderOffsetMinutes >= 0),
       assert(startMinutes != null || reminderOffsetMinutes == null);

  final String id;
  final String title;
  final String? note;
  final String dateKey;
  final int? startMinutes;
  final int durationMinutes;
  final int? reminderOffsetMinutes;
  final bool isDone;
  final DateTime createdAt;
  final DateTime updatedAt;
}
