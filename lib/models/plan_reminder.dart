class PlanReminder {
  const PlanReminder({
    required this.planId,
    required this.title,
    required this.scheduledAt,
  });

  final String planId;
  final String title;
  final DateTime scheduledAt;
}
