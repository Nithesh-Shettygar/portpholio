// lib/utils/color.dart
//
// Single source of truth for every color on the website.
//
// Change a value here and it reflects across the whole site, because every
// section imports [AppColors] instead of hardcoding hex codes or
// [Colors.black]/[Colors.white] directly.
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand base ──────────────────────────────────────────────
  static const Color orange = Color(0xFFF26A1B);
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);

  // ── Black scale (same values as Colors.black87 … black12) ───
  static const Color black87 = Color(0xDD000000);
  static const Color black54 = Color(0x8A000000);
  static const Color black45 = Color(0x73000000);
  static const Color black38 = Color(0x61000000);
  static const Color black26 = Color(0x42000000);
  static const Color black12 = Color(0x1F000000);

  // ── White scale (same values as Colors.white70 … white12) ───
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white54 = Color(0x8AFFFFFF);
  static const Color white38 = Color(0x61FFFFFF);
  static const Color white24 = Color(0x3DFFFFFF);
  static const Color white12 = Color(0x1FFFFFFF);

  // ── Orange ramp for ThemeData.primarySwatch ─────────────────
  static const MaterialColor orangeSwatch = MaterialColor(
    0xFFF26A1B,
    <int, Color>{
      50: Color(0xFFFFF3E8),
      100: Color(0xFFFFE3CC),
      200: Color(0xFFFFC79E),
      300: Color(0xFFFFA763),
      400: Color(0xFFFD8F3A),
      500: Color(0xFFF26A1B),
      600: Color(0xFFE56A12),
      700: Color(0xFFBF560E),
      800: Color(0xFF8A3F0B),
      900: Color(0xFF000000),
    },
  );

  // ── Non-theme brand color (real logo color, hover only) ─────
  static const Color cssBlue = Color(0xFF1572B6);
}
