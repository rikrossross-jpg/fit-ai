// lib/services/workout_generator.dart
import '../models/workout_item.dart';
import 'exercise_database.dart';
import '../models/difficulty_level.dart';

class WorkoutGenerator {
  static List<WorkoutItem> generateWorkout({
    required String goal,
    required String gender,
    required int minutes,
    required DifficultyLevel level,
  }) {
    final exercises = ExerciseDatabase.getExercises(goal, gender, level);
    if (exercises.isEmpty) {
      return [];
    }

    final perExercise = minutes ~/ exercises.length;
    final duration = perExercise < 1 ? 1 : perExercise;

    return exercises.map((e) {
      return WorkoutItem(exercise: e, duration: duration, level: level);
    }).toList();
  }

  /// Советы по технике для карточки упражнения (ключи совпадают с `exercise_card.dart`).
  static Map<String, String?> getExerciseAdvice(WorkoutItem item) {
    final name = item.exercise.name.toLowerCase();
    if (name.contains('присед')) {
      return {
        'совет': 'Колени следуют за носками, не заваливайте их внутрь.',
        'техника': 'Спина нейтральная, таз назад, контролируйте глубину.',
        'дыхание': 'Вниз — вдох, вверх — выдох.',
      };
    }
    if (name.contains('отжим')) {
      return {
        'совет': 'Тело — прямая линия от головы до пяток.',
        'техника': 'Локти под углом ~45°, не разводите в стороны.',
        'дыхание': 'Вниз — вдох, от пола — выдох.',
      };
    }
    if (name.contains('планк')) {
      return {
        'совет': 'Не провисайте в пояснице и не поднимайте таз слишком высоко.',
        'техника': 'Напрягите пресс и ягодицы, смотрите в пол.',
        'дыхание': 'Дышите ровно, без задержки на долго.',
      };
    }
    if (name.contains('бёрпи') || name.contains('берпи')) {
      return {
        'совет': 'Мягкое приземление после прыжка, приземляйтесь на всю стопу.',
        'техника': 'Отжимание — полная амплитуда, прыжок — взрывной, но контролируемый.',
        'дыхание': 'Ритмично: не задерживайте дыхание на всём цикле.',
      };
    }
    if (name.contains('бег')) {
      return {
        'совет': 'Начинайте с комфортного темпа, постепенно добавляйте скорость.',
        'техника': 'Корпус чуть вперёд, шаг короткий, приземление на середину стопы.',
        'дыхание': 'Ритм 2–3 шага вдох, 2–3 шага выдох.',
      };
    }
    if (name.contains('жим')) {
      return {
        'совет': 'Лопатки сведены, ноги устойчиво на полу.',
        'техника': 'Локти не разводите слишком широко, гриф — над серединой груди.',
        'дыхание': 'Опускание — вдох, жим — выдох.',
      };
    }
    return {
      'совет': 'Следите за техникой важнее, чем за количеством повторений.',
      'техника': 'Двигайтесь в полной амплитуде без рывков.',
      'дыхание': 'Не задерживайте дыхание во время усилия.',
    };
  }
}
