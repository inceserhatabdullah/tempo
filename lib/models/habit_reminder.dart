import 'package:tempo/models/habit.dart';

/// A single notification covering all habits that share the same time.
class HabitReminder {
  const HabitReminder({required this.scheduledAt, required this.habits});

  final DateTime scheduledAt;
  final List<Habit> habits;
}
