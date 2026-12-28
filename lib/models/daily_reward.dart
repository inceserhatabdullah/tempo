class DailyReward {
  const DailyReward({
    required this.dateKey,
    required this.plannedCount,
    required this.completedCount,
    required this.createdAt,
    required this.updatedAt,
    required this.celebrated,
    this.earnedAt,
  });

  final String dateKey;
  final int plannedCount;
  final int completedCount;
  final DateTime? earnedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool celebrated;

  double get completionRate {
    if (plannedCount == 0) return 0;
    return completedCount / plannedCount;
  }

  bool get isCompleted {
    return plannedCount > 0 && completedCount >= plannedCount;
  }
}
