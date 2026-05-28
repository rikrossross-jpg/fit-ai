// lib/models/workout_item.dart
import 'exercise.dart';
import 'difficulty_level.dart';

class WorkoutItem {
  final Exercise exercise;
  final int duration; // в минутах
  final DifficultyLevel level;
  final int? sets; // количество подходов (для силовых упражнений)
  final int? reps; // количество повторений (для силовых упражнений)
  final int? durationSeconds; // длительность в секундах (для кардио)

  WorkoutItem({
    required this.exercise,
    required this.duration,
    required this.level,
    this.sets,
    this.reps,
    this.durationSeconds,
  });
}