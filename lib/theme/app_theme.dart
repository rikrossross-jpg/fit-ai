import 'package:flutter/material.dart';

import 'sporty_motion.dart';

class AppColors {
  static const Color background = Color(0xFF0F0F0F);
  static const Color card = Color(0xFF1A1A1A);
  static const Color accent = Color(0xFF00F5D4);
  static const Color accentSoft = Color(0x3300F5D4);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.accent,
      surface: AppColors.card,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Colors.white70,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: SportyFadeSlideTransitionsBuilder(),
        TargetPlatform.iOS: SportyFadeSlideTransitionsBuilder(),
        TargetPlatform.linux: SportyFadeSlideTransitionsBuilder(),
        TargetPlatform.macOS: SportyFadeSlideTransitionsBuilder(),
        TargetPlatform.windows: SportyFadeSlideTransitionsBuilder(),
        TargetPlatform.fuchsia: SportyFadeSlideTransitionsBuilder(),
      },
    ),
  );
}