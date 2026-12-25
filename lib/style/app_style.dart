import 'package:flutter/material.dart';
import 'package:wallpaper/style/app_theme.dart';

class AppStyle {
  AppStyle._();

  static const TextStyle mainAppBar = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: AppColors.textMuted,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Colors.white,
  );

  static const TextStyle cardMeta = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: Colors.white70,
  );

  static const TextStyle chipActive = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: AppColors.primaryDark,
  );

  static const TextStyle chipInactive = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  static Color parseAvgColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.surfaceElevated;
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    }
    return AppColors.surfaceElevated;
  }
}
