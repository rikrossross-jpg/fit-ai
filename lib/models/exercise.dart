// lib/models/exercise.dart
class Exercise {
  final String name;       // название упражнения
  final String imagePath;  // путь к картинке
  final int calories;      // калории за подход или минуту

  Exercise({
    required this.name,
    required this.imagePath,
    required this.calories,
  });
}