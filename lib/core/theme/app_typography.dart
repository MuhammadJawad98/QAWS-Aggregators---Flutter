import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required Color color,
    required double height,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme textTheme(AppPalette palette) {
    final base = GoogleFonts.plusJakartaSansTextTheme();
    return base.copyWith(
      displaySmall: _base(
        size: 32,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.7,
        color: palette.textPrimary,
      ),
      headlineLarge: _base(
        size: 28,
        weight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.5,
        color: palette.textPrimary,
      ),
      headlineMedium: _base(
        size: 22,
        weight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.3,
        color: palette.textPrimary,
      ),
      headlineSmall: _base(
        size: 18,
        weight: FontWeight.w600,
        height: 1.3,
        color: palette.textPrimary,
      ),
      titleLarge: _base(
        size: 16,
        weight: FontWeight.w600,
        height: 1.35,
        color: palette.textPrimary,
      ),
      titleMedium: _base(
        size: 15,
        weight: FontWeight.w600,
        height: 1.4,
        color: palette.textPrimary,
      ),
      titleSmall: _base(
        size: 13,
        weight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
        color: palette.textPrimary,
      ),
      bodyLarge: _base(
        size: 16,
        weight: FontWeight.w400,
        height: 1.5,
        color: palette.textPrimary,
      ),
      bodyMedium: _base(
        size: 14,
        weight: FontWeight.w400,
        height: 1.5,
        color: palette.textPrimary,
      ),
      bodySmall: _base(
        size: 12,
        weight: FontWeight.w400,
        height: 1.45,
        color: palette.textSecondary,
      ),
      labelLarge: _base(
        size: 14,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: palette.textPrimary,
      ),
      labelMedium: _base(
        size: 12,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
        color: palette.textSecondary,
      ),
      labelSmall: _base(
        size: 11,
        weight: FontWeight.w500,
        height: 1.2,
        letterSpacing: 0.3,
        color: palette.textTertiary,
      ),
    );
  }
}
