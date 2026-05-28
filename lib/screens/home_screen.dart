import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/sporty_motion.dart';
import '../models/workout_item.dart';
import '../models/difficulty_level.dart';
import '../services/workout_generator.dart';
import '../services/auth_service.dart';
import '../services/calorie_calculator.dart';
import '../services/workout_history_service.dart';
import '../models/user.dart';
import '../widgets/exercise_card.dart';
import 'profile_screen.dart';
import 'nutrition_screen.dart';
import 'activity_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _currentUser;
  List<WorkoutItem> _workout = [];
  int _selectedMinutes = 30;
  DifficultyLevel _selectedLevel = DifficultyLevel.beginner;
  bool _isLoading = true;
  int _totalCalories = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _currentUser = user;
      _isLoading = false;
    });
    _generateWorkout();
  }

  void _generateWorkout() {
    if (_currentUser == null || !_currentUser!.isProfileComplete) {
      setState(() {
        _workout = [];
        _totalCalories = 0;
      });
      return;
    }

    final workout = WorkoutGenerator.generateWorkout(
      goal: _currentUser!.goal!,
      gender: _currentUser!.gender!,
      minutes: _selectedMinutes,
      level: _selectedLevel,
    );

    final calories = CalorieCalculator.calculateTotalCalories(workout, _currentUser!);

    setState(() {
      _workout = workout;
      _totalCalories = calories;
    });
  }

  Future<void> _saveWorkout() async {
    if (_currentUser == null || _workout.isEmpty) return;

    final success = await WorkoutHistoryService.saveWorkout(
      _currentUser!,
      _workout,
      _selectedMinutes,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
                ? 'Тренировка сохранена!' 
                : 'Ошибка при сохранении',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: SportyPulseLoader()),
      );
    }

    if (_currentUser == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('Ошибка загрузки пользователя')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const SportyBrandedTitle(text: 'FIT AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: AppColors.textPrimary),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
              _loadUser();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textPrimary),
            onPressed: _logout,
          ),
        ],
      ),
      body: _currentUser!.isProfileComplete
          ? _buildMainContent()
          : _buildIncompleteProfile(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Тренировки',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Активность',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Питание',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ActivityScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NutritionScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildIncompleteProfile() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_add,
              size: 80,
              color: AppColors.accent,
            ),
            const SizedBox(height: 20),
            const Text(
              "Заполните профиль",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Для получения персональных тренировок\nзаполните данные профиля",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
                _loadUser();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text(
                "Заполнить профиль",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Информация о пользователе
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: SportyMotion.medium,
            curve: SportyMotion.enter,
            builder: (context, v, child) {
              return Opacity(
                opacity: v,
                child: Transform.translate(
                  offset: Offset(0, 12 * (1 - v)),
                  child: child,
                ),
              );
            },
            child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accentSoft),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Рост: ${_currentUser!.height?.toStringAsFixed(0)} см',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        'Вес: ${_currentUser!.weight?.toStringAsFixed(1)} кг',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        'Цель: ${_currentUser!.goal}',
                        style: const TextStyle(color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
                if (_totalCalories > 0)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.85, end: 1),
                    duration: SportyMotion.snappy,
                    curve: SportyMotion.punch,
                    builder: (context, s, child) =>
                        Transform.scale(scale: s, child: child),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Калории',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '$_totalCalories',
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Настройки тренировки",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 15),
          // Выбор времени тренировки
          Text(
            "Время тренировки: $_selectedMinutes минут",
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Slider(
            value: _selectedMinutes.toDouble(),
            min: 15,
            max: 120,
            divisions: 21,
            label: '$_selectedMinutes минут',
            activeColor: AppColors.accent,
            onChanged: (value) {
              setState(() {
                _selectedMinutes = value.round();
              });
              _generateWorkout();
            },
          ),
          const SizedBox(height: 20),
          // Выбор уровня сложности
          const Text(
            "Уровень сложности",
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildLevelChip('Начинающий', DifficultyLevel.beginner),
              const SizedBox(width: 10),
              _buildLevelChip('Средний', DifficultyLevel.intermediate),
              const SizedBox(width: 10),
              _buildLevelChip('Продвинутый', DifficultyLevel.advanced),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            "Твоя тренировка",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 15),
          if (_workout.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text(
                  'Нет доступных упражнений',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else ...[
            ..._workout.asMap().entries.map(
                  (e) => StaggeredListItem(
                    index: e.key,
                    child: ExerciseCard(item: e.value),
                  ),
                ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Сохранить тренировку",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLevelChip(String label, DifficultyLevel level) {
    final isSelected = _selectedLevel == level;
    return AnimatedScale(
      scale: isSelected ? 1.05 : 1.0,
      duration: SportyMotion.snappy,
      curve: SportyMotion.punch,
      child: AnimatedContainer(
        duration: SportyMotion.snappy,
        curve: SportyMotion.enter,
        decoration: BoxDecoration(
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: ChoiceChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedLevel = level;
            });
            _generateWorkout();
          },
          selectedColor: AppColors.accent,
          labelStyle: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
