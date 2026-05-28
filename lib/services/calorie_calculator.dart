// lib/services/calorie_calculator.dart
import '../models/workout_item.dart';
import '../models/user.dart';

class CalorieCalculator {
  // Подсчет калорий для одного упражнения
  static int calculateExerciseCalories(WorkoutItem item, User user) {
    int baseCalories = item.exercise.calories;
    
    // Учитываем вес пользователя
    double weightMultiplier = (user.weight ?? 70) / 70;
    
    if (item.sets != null && item.reps != null) {
      // Силовое упражнение: калории = базовые * подходы * повторения * множитель веса
      return (baseCalories * item.sets! * item.reps! * weightMultiplier).round();
    } else if (item.durationSeconds != null) {
      // Кардио: калории = базовые * минуты * множитель веса
      int minutes = item.durationSeconds! ~/ 60;
      return (baseCalories * minutes * weightMultiplier).round();
    }
    
    return (baseCalories * weightMultiplier).round();
  }

  // Подсчет общего количества калорий за тренировку
  static int calculateTotalCalories(List<WorkoutItem> workout, User user) {
    int total = 0;
    for (var item in workout) {
      total += calculateExerciseCalories(item, user);
    }
    return total;
  }

  // Расчет базового метаболизма (BMR)
  static double calculateBMR(User user) {
    if (user.weight == null || user.height == null || user.gender == null) {
      return 0;
    }

    // Формула Миффлина-Сан Жеора
    double bmr;
    if (user.gender == 'мужчина') {
      bmr = 10 * user.weight! + 6.25 * user.height! - 5 * 30 + 5;
    } else {
      bmr = 10 * user.weight! + 6.25 * user.height! - 5 * 30 - 161;
    }

    return bmr;
  }

  // Рекомендуемое потребление калорий в день
  static int getRecommendedDailyCalories(User user) {
    double bmr = calculateBMR(user);
    
    // Умножаем на коэффициент активности (1.5 для умеренной активности)
    double dailyCalories = bmr * 1.5;
    
    // Корректируем в зависимости от цели
    if (user.goal == 'похудение') {
      dailyCalories -= 500; // Дефицит калорий для похудения
    } else if (user.goal == 'набор массы') {
      dailyCalories += 500; // Профицит калорий для набора массы
    }
    
    return dailyCalories.round();
  }
}



