class DailyRewardResult {
  const DailyRewardResult({
    required this.plannedCount,
    required this.completedCount,
  });

  final int plannedCount;
  final int completedCount;

  double get completionRate {
    if (plannedCount == 0) return 0;

    return completedCount / plannedCount;
  }

  bool get isEligible => plannedCount > 0;

  bool get isCompleted {
    return isEligible && completedCount >= plannedCount;
  }
}
