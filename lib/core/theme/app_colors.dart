import 'package:flutter/material.dart';

// ============================================================
// NekoPaws Design System — Color Tokens
// Source: Stitch project "NekoPaws" (Warm Professionalism theme)
// ============================================================

class AppColors {
  AppColors._();

  // Primary — Calico Orange Brown
  static const Color primary = Color(0xFF944A00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE67E22);
  static const Color onPrimaryContainer = Color(0xFF502600);
  static const Color primaryFixed = Color(0xFFFFDCC5);
  static const Color primaryFixedDim = Color(0xFFFFB783);
  static const Color onPrimaryFixed = Color(0xFF301400);
  static const Color onPrimaryFixedVariant = Color(0xFF713700);
  static const Color inversePrimary = Color(0xFFFFB783);

  // Secondary — Deep Terracotta
  static const Color secondary = Color(0xFFA23F00);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFC7127);
  static const Color onSecondaryContainer = Color(0xFF5C2000);
  static const Color secondaryFixed = Color(0xFFFFDBCD);
  static const Color secondaryFixedDim = Color(0xFFFFB595);
  static const Color onSecondaryFixed = Color(0xFF351000);
  static const Color onSecondaryFixedVariant = Color(0xFF7C2E00);

  // Tertiary — Warm Amber
  static const Color tertiary = Color(0xFF865300);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFD78800);
  static const Color onTertiaryContainer = Color(0xFF482B00);
  static const Color tertiaryFixed = Color(0xFFFFDDB9);
  static const Color tertiaryFixedDim = Color(0xFFFFB961);
  static const Color onTertiaryFixed = Color(0xFF2B1700);
  static const Color onTertiaryFixedVariant = Color(0xFF663E00);

  // Surface
  static const Color surface = Color(0xFFFFF8F6);
  static const Color surfaceDim = Color(0xFFF8D1CB);
  static const Color surfaceBright = Color(0xFFFFF8F6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFFF0EE);
  static const Color surfaceContainer = Color(0xFFFFE9E5);
  static const Color surfaceContainerHigh = Color(0xFFFFE2DD);
  static const Color surfaceContainerHighest = Color(0xFFFFDAD4);
  static const Color surfaceCream = Color(0xFFFFF8F0);
  static const Color surfaceWarm = Color(0xFFFAF3E0);
  static const Color surfaceVariant = Color(0xFFFFDAD4);

  // On Surface
  static const Color onSurface = Color(0xFF2B1613);
  static const Color onSurfaceVariant = Color(0xFF564337);
  static const Color inverseSurface = Color(0xFF422A26);
  static const Color inverseOnSurface = Color(0xFFFFEDEA);

  // Background
  static const Color background = Color(0xFFFFF8F6);
  static const Color onBackground = Color(0xFF2B1613);

  // Error
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Outline
  static const Color outline = Color(0xFF897365);
  static const Color outlineVariant = Color(0xFFDCC1B1);

  // Custom Brand
  static const Color accentBrown = Color(0xFF5D4037);
  static const Color statusHealthy = Color(0xFF27AE60);
  static const Color statusWarning = Color(0xFFE74C3C);

  // Surface tint
  static const Color surfaceTint = Color(0xFF944A00);
}

/// Extension untuk mengambil warna yang adaptif terhadap tema (light/dark)
extension AppColorsTheme on BuildContext {
  Color get surfaceColor => Theme.of(this).colorScheme.surface;
  Color get surfaceContainerColor => Theme.of(this).colorScheme.surfaceContainer;
  Color get surfaceContainerLowColor => Theme.of(this).colorScheme.surfaceContainerLow;
  Color get surfaceContainerLowestColor => Theme.of(this).colorScheme.surfaceContainerLowest;
  Color get scaffoldColor => Theme.of(this).scaffoldBackgroundColor;
  Color get onSurfaceColor => Theme.of(this).colorScheme.onSurface;
  Color get onSurfaceVariantColor => Theme.of(this).colorScheme.onSurfaceVariant;
}
