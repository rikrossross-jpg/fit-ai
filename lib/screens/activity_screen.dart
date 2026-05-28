import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/workout_history_service.dart';
import '../models/user.dart';
import '../models/workout_history.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  static const _weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  User? _currentUser;
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;
  int _selectedDays = 7;

  /// Ключи дней `yyyy-MM-dd` от старых к новым за последние [dayCount] календарных дней включая сегодня.
  List<String> _timelineDayKeys(int dayCount) {
    if (dayCount < 1) return [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(dayCount, (i) {
      final d = today.subtract(Duration(days: dayCount - 1 - i));
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    });
  }

  Map<String, int> _intValuesByDay(dynamic raw) {
    if (raw is! Map) return {};
    final out = <String, int>{};
    raw.forEach((k, v) {
      final key = k.toString();
      if (v is int) {
        out[key] = v;
      } else if (v is double) {
        out[key] = v.round();
      } else {
        out[key] = int.tryParse(v.toString()) ?? 0;
      }
    });
    return out;
  }

  DateTime? _parseDayKey(String key) {
    try {
      final p = key.split('-');
      if (p.length != 3) return null;
      return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await AuthService.getCurrentUser();
    if (user != null) {
      final stats = await WorkoutHistoryService.getStatistics(user, days: _selectedDays);
      setState(() {
        _currentUser = user;
        _statistics = stats;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    if (_currentUser == null || _statistics == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            "Активность",
            style: TextStyle(color: AppColors.textPrimary),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Text(
            'Нет данных об активности',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final caloriesByDay = _intValuesByDay(_statistics!['caloriesByDay']);
    final minutesByDay = _intValuesByDay(_statistics!['minutesByDay']);
    final totalCalories = _statistics!['totalCalories'] is int
        ? _statistics!['totalCalories'] as int
        : (_statistics!['totalCalories'] as num).round();
    final totalMinutes = _statistics!['totalMinutes'] is int
        ? _statistics!['totalMinutes'] as int
        : (_statistics!['totalMinutes'] as num).round();
    final workoutCount = _statistics!['workoutCount'] is int
        ? _statistics!['workoutCount'] as int
        : (_statistics!['workoutCount'] as num).round();

    final timeline = _timelineDayKeys(_selectedDays);
    final hasAnyActivity =
        caloriesByDay.values.any((v) => v > 0) || minutesByDay.values.any((v) => v > 0);

    int maxCalories = 1;
    for (final key in timeline) {
      final v = caloriesByDay[key] ?? 0;
      if (v > maxCalories) maxCalories = v;
    }
    if (maxCalories < 1) maxCalories = 1;

    int maxMinutes = 1;
    for (final key in timeline) {
      final v = minutesByDay[key] ?? 0;
      if (v > maxMinutes) maxMinutes = v;
    }
    if (maxMinutes < 1) maxMinutes = 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Активность",
          style: TextStyle(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Выбор периода
            Row(
              children: [
                _buildPeriodChip('7 дней', 7),
                const SizedBox(width: 10),
                _buildPeriodChip('14 дней', 14),
                const SizedBox(width: 10),
                _buildPeriodChip('30 дней', 30),
              ],
            ),
            const SizedBox(height: 30),
            // Статистика
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Тренировок',
                    workoutCount.toString(),
                    Icons.fitness_center,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    'Минут',
                    totalMinutes.toString(),
                    Icons.timer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildStatCard(
              'Калорий сожжено',
              totalCalories.toString(),
              Icons.local_fire_department,
              fullWidth: true,
            ),
            const SizedBox(height: 30),
            _buildDailyChartCard(
              title: 'Калории по дням',
              subtitle: hasAnyActivity
                  ? 'Сумма ккал за каждый день периода'
                  : 'Сохраните тренировку — здесь появится активность по дням',
              timeline: timeline,
              valueForDay: (day) => caloriesByDay[day] ?? 0,
              maxValue: maxCalories,
              unit: 'ккал',
              icon: Icons.local_fire_department_outlined,
            ),
            const SizedBox(height: 30),
            // График минут
            _buildDailyChartCard(
              title: 'Минуты тренировок по дням',
              subtitle: hasAnyActivity
                  ? 'Сколько минут тренировались в каждый день'
                  : 'Низкий столбец — день без тренировки',
              timeline: timeline,
              valueForDay: (day) => minutesByDay[day] ?? 0,
              maxValue: maxMinutes,
              unit: 'мин',
              icon: Icons.timer_outlined,
            ),
            const SizedBox(height: 30),
            // История тренировок
            const Text(
              "История тренировок",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 15),
            ...(_statistics!['recentHistory'] as List<WorkoutHistory>)
                .reversed
                .map((workout) {
              final date = workout.date;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentSoft),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('dd.MM.yyyy HH:mm').format(date),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${workout.totalMinutes} минут',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${workout.totalCalories} ккал',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static const double _chartPlotHeight = 128;

  Widget _buildDailyChartCard({
    required String title,
    required String subtitle,
    required List<String> timeline,
    required int Function(String dayKey) valueForDay,
    required int maxValue,
    required String unit,
    required IconData icon,
  }) {
    final barWidth = timeline.length > 14 ? 32.0 : 40.0;
    final gap = timeline.length > 14 ? 6.0 : 8.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < timeline.length; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        _chartDayColumn(
                          dayKey: timeline[i],
                          value: valueForDay(timeline[i]),
                          maxValue: maxValue,
                          barWidth: barWidth,
                          unit: unit,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            width: double.infinity,
            color: AppColors.accentSoft,
          ),
        ],
      ),
    );
  }

  Widget _chartDayColumn({
    required String dayKey,
    required int value,
    required int maxValue,
    required double barWidth,
    required String unit,
  }) {
    final date = _parseDayKey(dayKey);
    final weekday = date != null
        ? _weekdaysShort[date.weekday - 1]
        : '';
    final dateLabel =
        date != null ? DateFormat('dd.MM').format(date) : dayKey;

    final safeMax = maxValue < 1 ? 1 : maxValue;
    final barH = value > 0
        ? (value / safeMax * _chartPlotHeight).clamp(10.0, _chartPlotHeight)
        : 5.0;
    final barColor =
        value > 0 ? AppColors.accent : const Color(0x33FFFFFF);

    return SizedBox(
      width: barWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _chartPlotHeight + 22,
            child: Column(
              children: [
                const Spacer(),
                if (value > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      value.toString(),
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                Tooltip(
                  message: value > 0
                      ? '$value $unit · $weekday $dateLabel'
                      : 'Нет тренировки · $weekday $dateLabel',
                  child: Container(
                    width: barWidth,
                    height: barH,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            weekday,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            dateLabel,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String label, int days) {
    final isSelected = _selectedDays == days;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedDays = days;
          _isLoading = true;
        });
        _loadData();
      },
      selectedColor: AppColors.accent,
      labelStyle: TextStyle(
        color: isSelected ? Colors.black : Colors.white,
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, {bool fullWidth = false}) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentSoft),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.accent, size: 32),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

