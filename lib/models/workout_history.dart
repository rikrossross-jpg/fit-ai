// lib/models/workout_history.dart
import 'workout_item.dart';

class WorkoutHistory {
  final DateTime date;
  final List<WorkoutItem> exercises;
  final int totalMinutes;
  final int totalCalories;

  WorkoutHistory({
    required this.date,
    required this.exercises,
    required this.totalMinutes,
    required this.totalCalories,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'totalMinutes': totalMinutes,
      'totalCalories': totalCalories,
      'exercises': exercises.map((e) => {
        'exerciseName': e.exercise.name,
        'sets': e.sets,
        'reps': e.reps,
        'durationSeconds': e.durationSeconds,
      }).toList(),
    };
  }

  factory WorkoutHistory.fromJson(Map<String, dynamic> json) {
    return WorkoutHistory(
      date: DateTime.parse(json['date'] as String),
      exercises: [],
      totalMinutes: (json['totalMinutes'] as num).toInt(),
      totalCalories: (json['totalCalories'] as num).toInt(),
    );
  }

  /// Ответ API: поле даты — `date` (ISO).
  factory WorkoutHistory.fromApiJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    final dateStr = rawDate is String
        ? rawDate
        : (json['workout_date'] as String? ?? '');
    return WorkoutHistory(
      date: DateTime.parse(dateStr),
      exercises: [],
      totalMinutes: (json['totalMinutes'] as num).toInt(),
      totalCalories: (json['totalCalories'] as num).toInt(),
    );
  }
}
