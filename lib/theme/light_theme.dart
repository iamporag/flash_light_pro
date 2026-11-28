import 'package:flutter/material.dart';

import 'package:flash_light_pro/theme/app_colors.dart';
ThemeData buildLightTheme() {
  final base = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.light,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.textPrimary,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.background,
      displayColor: AppColors.background,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.accent,
      thumbColor: AppColors.accent,
      inactiveTrackColor: AppColors.surfaceBorder,
      overlayColor: AppColors.accentOverlay,
      valueIndicatorColor: AppColors.accent,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(color: AppColors.textPrimary),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.textPrimary,
      modalBackgroundColor: AppColors.textPrimary,
      showDragHandle: true,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.surfaceBorder),
    iconTheme: const IconThemeData(color: AppColors.background),
  );
}