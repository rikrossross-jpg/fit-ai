import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Кривые и длительности в «энергичном» стиле.
class SportyMotion {
  SportyMotion._();

  static const Curve enter = Curves.easeOutCubic;
  static const Curve punch = Curves.easeOutBack;
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration snappy = Duration(milliseconds: 220);
}

/// Переходы между экранами: лёгкий сдвиг + fade.
class SportyFadeSlideTransitionsBuilder extends PageTransitionsBuilder {
  const SportyFadeSlideTransitionsBuilder();

  @override
  Widget buildTransitions<T extends Object?>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: SportyMotion.enter,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.04, 0.015),
        end: Offset.zero,
      ).animate(curved),
      child: FadeTransition(opacity: curved, child: child),
    );
  }
}

/// Фон с диагональными «скоростными» линиями и лёгким пульсом неона.
class SportyAmbientBackground extends StatefulWidget {
  const SportyAmbientBackground({super.key});

  @override
  State<SportyAmbientBackground> createState() => _SportyAmbientBackgroundState();
}

class _SportyAmbientBackgroundState extends State<SportyAmbientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return CustomPaint(
          painter: _SpeedLinesPainter(phase: _c.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _SpeedLinesPainter extends CustomPainter {
  _SpeedLinesPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final baseAlpha = 0.04 + 0.035 * math.sin(phase * math.pi * 2);
    final paint = Paint()
      ..color = AppColors.accent.withValues(alpha: baseAlpha)
      ..strokeWidth = 1;
    final shift = phase * 36;
    const step = 26.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x + shift, 0),
        Offset(x + size.height * 0.92 + shift, size.height),
        paint,
      );
    }
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.12 + 0.06 * math.sin(phase * math.pi * 2)),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.88, size.height * 0.12),
        radius: size.shortestSide * 0.55,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.12),
      size.shortestSide * 0.5,
      glow,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeedLinesPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Появление колонки блоками снизу с лёгкой задержкой.
class StaggeredColumn extends StatelessWidget {
  const StaggeredColumn({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.stepMs = 70,
    this.baseMs = 320,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final int stepMs;
  final int baseMs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++)
          _StaggerTile(
            index: i,
            stepMs: stepMs,
            baseMs: baseMs,
            child: children[i],
          ),
      ],
    );
  }
}

class _StaggerTile extends StatelessWidget {
  const _StaggerTile({
    required this.index,
    required this.stepMs,
    required this.baseMs,
    required this.child,
  });

  final int index;
  final int stepMs;
  final int baseMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: baseMs + index * stepMs),
      curve: SportyMotion.enter,
      builder: (context, v, c) {
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - v)),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}

/// Элемент списка появляется при смене индекса (например, карточки тренировки).
class StaggeredListItem extends StatelessWidget {
  const StaggeredListItem({
    super.key,
    required this.index,
    required this.child,
    this.stepMs = 55,
    this.baseMs = 280,
  });

  final int index;
  final int stepMs;
  final int baseMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: baseMs + index * stepMs),
      curve: SportyMotion.enter,
      builder: (context, v, c) {
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(18 * (1 - v), 0),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}

/// Загрузочные три пульсирующих «мяча».
class SportyPulseLoader extends StatefulWidget {
  const SportyPulseLoader({super.key});

  @override
  State<SportyPulseLoader> createState() => _SportyPulseLoaderState();
}

class _SportyPulseLoaderState extends State<SportyPulseLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_c.value + i * 0.22) % 1.0;
            final wave = (math.sin(t * math.pi * 2) * 0.5 + 0.5);
            final scale = 0.55 + 0.45 * wave;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.45 * wave),
                        blurRadius: 10,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Лёгкая «живая» подпись в AppBar.
class SportyBrandedTitle extends StatefulWidget {
  const SportyBrandedTitle({super.key, required this.text});

  final String text;

  @override
  State<SportyBrandedTitle> createState() => _SportyBrandedTitleState();
}

class _SportyBrandedTitleState extends State<SportyBrandedTitle>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final s = 1.0 + 0.03 * math.sin(_c.value * math.pi * 2);
        return Transform.scale(
          scale: s,
          child: Text(
            widget.text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 2 + _c.value * 0.5,
              color: AppColors.accent,
              shadows: [
                Shadow(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  blurRadius: 8 + 4 * _c.value,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
