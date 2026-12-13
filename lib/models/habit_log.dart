class HabitLog {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.completedAt,
  });

  final String id;
  final String habitId;
  final String dateKey;
  final DateTime completedAt;
}
