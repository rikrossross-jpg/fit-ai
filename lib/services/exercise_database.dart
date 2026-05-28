// lib/services/exercise_database.dart
import '../models/exercise.dart';
import '../models/difficulty_level.dart';

class ExerciseDatabase {
  static List<Exercise> getExercises(String goal, String gender, DifficultyLevel level) {
    List<Exercise> exercises = [];
    
    if (goal == "похудение") {
      if (level == DifficultyLevel.beginner) {
        exercises = [
          Exercise(name: "Бег (легкий)", imagePath: "assets/exercises/running.png", calories: 8),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 6),
          Exercise(name: "Планка", imagePath: "assets/exercises/plank.png", calories: 5),
        ];
      } else if (level == DifficultyLevel.intermediate) {
        exercises = [
          Exercise(name: "Бег (средний)", imagePath: "assets/exercises/running.png", calories: 12),
          Exercise(name: "Бёрпи", imagePath: "assets/exercises/burpee.png", calories: 15),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 10),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 10),
        ];
      } else { // advanced
        exercises = [
          Exercise(name: "Бег (интенсивный)", imagePath: "assets/exercises/running.png", calories: 15),
          Exercise(name: "Бёрпи (усиленные)", imagePath: "assets/exercises/burpee.png", calories: 18),
          Exercise(name: "Приседания с прыжком", imagePath: "assets/exercises/squat.png", calories: 12),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 12),
          Exercise(name: "Планка (динамическая)", imagePath: "assets/exercises/plank.png", calories: 10),
        ];
      }
    } else if (goal == "набор массы") {
      if (level == DifficultyLevel.beginner) {
        exercises = [
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 12),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 10),
          Exercise(name: "Планка", imagePath: "assets/exercises/plank.png", calories: 8),
        ];
      } else if (level == DifficultyLevel.intermediate) {
        exercises = [
          Exercise(name: "Жим лёжа", imagePath: "assets/exercises/bench_press.png", calories: 18),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 16),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 14),
          Exercise(name: "Планка", imagePath: "assets/exercises/plank.png", calories: 10),
        ];
      } else { // advanced
        exercises = [
          Exercise(name: "Жим лёжа (тяжелый)", imagePath: "assets/exercises/bench_press.png", calories: 22),
          Exercise(name: "Приседания со штангой", imagePath: "assets/exercises/squat.png", calories: 20),
          Exercise(name: "Отжимания (с весом)", imagePath: "assets/exercises/pushups.png", calories: 18),
          Exercise(name: "Планка (продвинутая)", imagePath: "assets/exercises/plank.png", calories: 12),
          Exercise(name: "Бёрпи", imagePath: "assets/exercises/burpee.png", calories: 15),
        ];
      }
    } else { // поддержание формы
      if (level == DifficultyLevel.beginner) {
        exercises = [
          Exercise(name: "Планка", imagePath: "assets/exercises/plank.png", calories: 5),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 6),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 7),
        ];
      } else if (level == DifficultyLevel.intermediate) {
        exercises = [
          Exercise(name: "Планка", imagePath: "assets/exercises/plank.png", calories: 7),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 8),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 9),
          Exercise(name: "Бег", imagePath: "assets/exercises/running.png", calories: 10),
        ];
      } else { // advanced
        exercises = [
          Exercise(name: "Планка (динамическая)", imagePath: "assets/exercises/plank.png", calories: 9),
          Exercise(name: "Приседания", imagePath: "assets/exercises/squat.png", calories: 10),
          Exercise(name: "Отжимания", imagePath: "assets/exercises/pushups.png", calories: 11),
          Exercise(name: "Бег", imagePath: "assets/exercises/running.png", calories: 12),
          Exercise(name: "Бёрпи", imagePath: "assets/exercises/burpee.png", calories: 13),
        ];
      }
    }
    
    return exercises;
  }
}