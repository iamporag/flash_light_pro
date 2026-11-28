import 'package:flutter/material.dart';

/// Shared visual tokens for the dark premium theme.
///
/// Component-specific decoration (gradients, glows) stays with its widget; the
/// values here are the ones shared by more than one screen or by the theme.
abstract final class AppColors {
  static const Color accent = Color(0xFFFFC94D);
  static const Color accentAlt = Color(0xFF6FD3FF);
  static const Color background = Color(0xFF0A0F1E);
  static const Color backgroundGlow = Color(0xFF1B2542);
  static const Color surface = Color(0xFF161D31);
  static const Color surfaceHigh = Color(0xFF232D49);
  static const Color textPrimary = Color(0xFFF4F6FF);
  static const Color textMuted = Color(0xFF9BA5C2);
  static const Color danger = Color(0xFFFF6B6B);

  static const Color warm = Color(0xFFFFD9A0);
  static const Color neutral = Color(0xFFFFFFFF);
  static const Color cool = Color(0xFFCCE4FF);

  static const Color onAccent = Color(0xFF201A05);
  static const Color track = Color(0x33FFFFFF);
  static const Color accentOverlay = Color(0x33FFC94D);
  static const Color divider = Color(0x1FFFFFFF);
  static const Color surfaceBorder = Color(0x14FFFFFF);
}

/// Shared spacing steps used across screens and cards.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 32;
}

/// Shared corner radii.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 14;
  static const double xl = 16;
  static const double xxl = 20;
}

/// Shared motion durations. Screens that honour reduced motion pass
/// [Duration.zero] instead.
abstract final class AppDurations {
  static const Duration chip = Duration(milliseconds: 220);
  static const Duration quick = Duration(milliseconds: 180);
}

