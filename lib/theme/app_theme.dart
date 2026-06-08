import 'package:flutter/material.dart';

// ─── Design Tokens (dari Figma: aplikasi mobile) ───────────────────────────
// Primary gradient: #7b6cf6 → #9980fa
// Reminder gradient header: #6ecfb3 → #7b6cf6
// Profile gradient: #7b6cf6 → #9980fa

class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF7B6CF6);
  static const primaryLight = Color(0xFF9980FA);
  static const primarySoft = Color(0xFFEEF0FE);

  // Background
  static const background = Color(0xFFF6F6FA);
  static const surface = Colors.white;

  // Text
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF8C8CA6);
  static const textMuted = Color(0xFFA6A6BF);
  static const textLight = Color(0xFF9999B2);

  // Status colors
  static const done = Color(0xFF1AA64D);
  static const doneBg = Color(0xFFE0FAE5);
  static const hydration = Color(0xFF6ECFB3);
  static const hydrationBg = Color(0xFFE0F7F7);
  static const urgent = Color(0xFFFF7043);
  static const urgentBg = Color(0xFFFFF0EC);
  static const rest = Color(0xFF8033CC);
  static const restBg = Color(0xFFFAF0FF);

  // Bottom nav
  static const navActive = primary;
  static const navInactive = Color(0xFF9999B2);

  // Accent
  static const green = Color(0xFF52C97A);
  static const teal = Color(0xFF1A9999);
}

class AppTextStyles {
  AppTextStyles._();

  static const _base = TextStyle(fontFamily: 'Inter', package: null);

  static TextStyle heading1 = _base.copyWith(
    fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );
  static TextStyle heading2 = _base.copyWith(
    fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );
  static TextStyle heading3 = _base.copyWith(
    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle body = _base.copyWith(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
  );
  static TextStyle bodyMedium = _base.copyWith(
    fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
  );
  static TextStyle caption = _base.copyWith(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle label = _base.copyWith(
    fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
  );
  static TextStyle cardTitle = _base.copyWith(
    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle cardSubtitle = _base.copyWith(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
}

// Reusable BoxShadow dari Figma: shadow-[0px_4px_16px_0px_rgba(51,26,102,0.08)]
List<BoxShadow> cardShadow = [
  BoxShadow(
    color: const Color(0xFF331A66).withOpacity(0.08),
    blurRadius: 16,
    offset: const Offset(0, 4),
  ),
];

List<BoxShadow> navShadow = [
  BoxShadow(
    color: const Color(0xFF331A66).withOpacity(0.10),
    blurRadius: 16,
    offset: const Offset(0, -4),
  ),
];

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.primaryLight,
      surface: AppColors.surface,
    ),
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 6,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.navActive,
      unselectedItemColor: AppColors.navInactive,
      selectedLabelStyle: TextStyle(
        fontFamily: 'Inter', fontSize: 10, fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: 'Inter', fontSize: 10, fontWeight: FontWeight.w400,
      ),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}
