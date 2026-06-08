import 'package:flutter/material.dart';

// Design tokens — diambil LANGSUNG dari Figma page "aplikasi mobile"
// Jangan ubah tanpa update Figma terlebih dahulu.
class AppColors {
  AppColors._();

  // ── Brand primary ──────────────────────────────────────────────────
  static const primary        = Color(0xFF7B6CF6); // purple utama
  static const primaryLight   = Color(0xFF9980FA); // gradient ujung
  static const primaryWave    = Color(0xFFA98CF9); // gelombang login/register
  static const primarySoft    = Color(0xFFEEF0FE); // chip / badge bg

  // ── Splash gradient ────────────────────────────────────────────────
  // from #7b6cf6 via #9980fa to #f9a8c9
  static const splashPink     = Color(0xFFF9A8C9);

  // ── Onboarding background ──────────────────────────────────────────
  static const onboardingBg   = Color(0xFFFCFAFF);

  // ── Form field background ──────────────────────────────────────────
  static const fieldBg        = Color(0xFFF4F4F8);
  static const fieldBorder    = Color(0xFFE0E0E5);

  // ── Text ───────────────────────────────────────────────────────────
  static const textDark       = Color(0xFF1A1A2E);
  static const textLabel      = Color(0xFF4D4D73);
  static const textMuted      = Color(0xFF80809E);
  static const textPlaceholder= Color(0xFFA6A6BF);
  static const textOnPrimary  = Colors.white;

  // ── Button shadow ──────────────────────────────────────────────────
  // shadow-[0px_8px_20px_0px_rgba(123,108,246,0.35)]
  static final buttonShadow = [
    BoxShadow(
      color: const Color(0xFF7B6CF6).withOpacity(0.35),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}
