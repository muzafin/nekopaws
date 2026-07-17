import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

// ============================================================
// NekoPaws Typography System
// Headline/Body: Hanken Grotesk (modern, structured)
// Label/Mono: JetBrains Mono (technical precision for logs)
// ============================================================

class AppTextStyles {
  AppTextStyles._();

  // --- Hanken Grotesk (Headline & Body) ---

  static TextStyle displayLg = GoogleFonts.hankenGrotesk(
    fontSize: 57,
    fontWeight: FontWeight.w700,
    height: 64 / 57,
    letterSpacing: -0.25,

  );

  static TextStyle headlineLg = GoogleFonts.hankenGrotesk(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 40 / 32,

  );

  static TextStyle headlineLgMobile = GoogleFonts.hankenGrotesk(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 36 / 28,

  );

  static TextStyle titleMd = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    letterSpacing: 0.15,

  );

  static TextStyle bodyLg = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,

  );

  static TextStyle bodyMd = GoogleFonts.hankenGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,

  );

  // --- JetBrains Mono (Labels & Technical Data) ---

  static TextStyle labelMd = GoogleFonts.jetBrainsMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,

  );

  static TextStyle labelSm = GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 16 / 11,

  );

  // Specific usage helpers
  static TextStyle appTitle = GoogleFonts.hankenGrotesk(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
    letterSpacing: -0.5,
  );

  static TextStyle buttonPrimary = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: AppColors.onPrimary,
    letterSpacing: 0.1,
  );

  static TextStyle tagline = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,

  );
}
