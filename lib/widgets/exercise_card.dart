import 'package:flutter/material.dart';
import '../models/workout_item.dart';
import '../theme/app_theme.dart';
import '../theme/sporty_motion.dart';
import '../services/workout_generator.dart';

class ExerciseCard extends StatefulWidget {
  final WorkoutItem item;
  const ExerciseCard({super.key, required this.item});

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  bool _showAdvice = false;

  @override
  Widget build(BuildContext context) {
    final advice = WorkoutGenerator.getExerciseAdvice(widget.item);

    return AnimatedContainer(
      duration: SportyMotion.medium,
      curve: SportyMotion.enter,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _showAdvice
              ? AppColors.accent.withValues(alpha: 0.5)
              : AppColors.accentSoft,
          width: _showAdvice ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: _showAdvice ? 0.14 : 0.05),
            blurRadius: _showAdvice ? 22 : 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey<String>(widget.item.exercise.name),
            tween: Tween(begin: 0.92, end: 1),
            duration: SportyMotion.medium,
            curve: SportyMotion.punch,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ColoredBox(
                  color: const Color(0xFF121212),
                  child: Image.asset(
                    widget.item.exercise.imagePath,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.fitness_center,
                          size: 60,
                          color: AppColors.accent,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.item.exercise.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: AnimatedRotation(
                  turns: _showAdvice ? 0.5 : 0,
                  duration: SportyMotion.snappy,
                  curve: SportyMotion.enter,
                  child: const Icon(
                    Icons.expand_more,
                    color: AppColors.accent,
                    size: 28,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _showAdvice = !_showAdvice;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (widget.item.sets != null && widget.item.reps != null)
            Text(
              '${widget.item.sets} подходов x ${widget.item.reps} повторений',
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (widget.item.durationSeconds != null)
            Text(
              'Время: ${widget.item.durationSeconds! ~/ 60} минут',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          AnimatedSize(
            duration: SportyMotion.medium,
            curve: SportyMotion.enter,
            alignment: Alignment.topCenter,
            child: _showAdvice && advice.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      const Divider(color: AppColors.accentSoft),
                      const SizedBox(height: 8),
                      if (advice['совет'] != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb,
                                  color: AppColors.accent, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  advice['совет']!,
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (advice['техника'] != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline,
                                  color: AppColors.textSecondary, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Техника: ${advice['техника']!}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (advice['дыхание'] != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.air,
                                  color: AppColors.textSecondary, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Дыхание: ${advice['дыхание']!}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
