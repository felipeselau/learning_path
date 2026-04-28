import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5b4cff);
  static const Color primaryGradientStart = Color(0xFF7c3aed);
  static const Color primaryGradientEnd = Color(0xFF5b4cff);

  static const Color success = Color(0xFF22c55e);
  static const Color xpGold = Color(0xFFfbbf24);
  static const Color streakFlame = Color(0xFFf97316);

  static const Color destructive = Color(0xFFd4183d);

  static const Color background = Color(0xFFf7f8fa);
  static const Color foreground = Color(0xFF1f1f1f);
  static const Color card = Color(0xFFffffff);
  static const Color cardForeground = Color(0xFF1f1f1f);

  static const Color secondary = Color(0xFFefecfc);
  static const Color muted = Color(0xFFececf0);
  static const Color mutedForeground = Color(0xFF717182);
  static const Color accent = Color(0xFFe9ebef);

  static const Color border = Color(0x14000000);
  static const Color inputBackground = Color(0xFFf3f3f5);

  static const Color backgroundDark = Color(0xFF0a0a0a);
  static const Color foregroundDark = Color(0xFFfafafa);
  static const Color cardDark = Color(0xFF1c1c1e);
  static const Color cardForegroundDark = Color(0xFFfafafa);

  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get xpCardGradient => primaryGradient;
}
