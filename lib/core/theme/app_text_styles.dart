import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static const TextStyle appBarTitle = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle screenTitle = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.8,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMain = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w800,
    color: AppColors.textSecondary,
    letterSpacing: 1.0,
  );

  // --- Aliases de compatibilité pour éviter les erreurs de compilation ---
  static const TextStyle h2 = sectionTitle;
  static const TextStyle h1 = screenTitle;
  static const TextStyle label = labelSmall;
  static const TextStyle bodyMedium = bodyMain;
  static const TextStyle bodySmall = bodySecondary;
  static const TextStyle screenSubtitle = bodySecondary;
  static const TextStyle cardSubtitle = bodySecondary;
  static const TextStyle brandTitle = appBarTitle;
  static const TextStyle input = bodyMain;
  static const TextStyle link = bodySecondary;
  static const TextStyle linkBold = bodyMain;
}
