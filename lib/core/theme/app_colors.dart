import 'package:flutter/material.dart';

/// Semantic color tokens. Widgets must use these instead of raw hex values.
/// Dark-mode counterparts can be added later via [AppPalette.dark].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.error,
    required this.errorSurface,
    required this.info,
    required this.infoSurface,
    required this.border,
    required this.divider,
    required this.overlay,
    required this.skeleton,
  });

  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color error;
  final Color errorSurface;
  final Color info;
  final Color infoSurface;
  final Color border;
  final Color divider;
  final Color overlay;
  final Color skeleton;

  static const AppPalette light = AppPalette(
    primary: Color(0xFF0F3D3A),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF0F766E),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFF3F6F5),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFE8EEEC),
    textPrimary: Color(0xFF10211F),
    textSecondary: Color(0xFF4B5F5C),
    textTertiary: Color(0xFF6B7F7C),
    success: Color(0xFF047857),
    successSurface: Color(0xFFD1FAE5),
    warning: Color(0xFFC2410C),
    warningSurface: Color(0xFFFFEDD5),
    error: Color(0xFFDC2626),
    errorSurface: Color(0xFFFEE2E2),
    info: Color(0xFF1D4ED8),
    infoSurface: Color(0xFFDBEAFE),
    border: Color(0xFFD7E2DF),
    divider: Color(0xFFE4EBE9),
    overlay: Color(0x990C1918),
    skeleton: Color(0xFFD7E2DF),
  );

  /// Prepared for a later dark-theme rollout. Not wired yet.
  static const AppPalette dark = AppPalette(
    primary: Color(0xFFCCFBF1),
    onPrimary: Color(0xFF042F2E),
    accent: Color(0xFF2DD4BF),
    onAccent: Color(0xFF042F2E),
    background: Color(0xFF042F2E),
    surface: Color(0xFF0F3D3A),
    surfaceMuted: Color(0xFF115E59),
    textPrimary: Color(0xFFF0FDFA),
    textSecondary: Color(0xFF99F6E4),
    textTertiary: Color(0xFF5EEAD4),
    success: Color(0xFF6EE7B7),
    successSurface: Color(0xFF064E3B),
    warning: Color(0xFFFDBA74),
    warningSurface: Color(0xFF7C2D12),
    error: Color(0xFFF87171),
    errorSurface: Color(0xFF7F1D1D),
    info: Color(0xFF93C5FD),
    infoSurface: Color(0xFF1E3A8A),
    border: Color(0xFF115E59),
    divider: Color(0xFF0F3D3A),
    overlay: Color(0xCC042F2E),
    skeleton: Color(0xFF115E59),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
  }

  @override
  AppPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? error,
    Color? errorSurface,
    Color? info,
    Color? infoSurface,
    Color? border,
    Color? divider,
    Color? overlay,
    Color? skeleton,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      info: info ?? this.info,
      infoSurface: infoSurface ?? this.infoSurface,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      overlay: overlay ?? this.overlay,
      skeleton: skeleton ?? this.skeleton,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSurface: Color.lerp(infoSurface, other.infoSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
    );
  }
}

/// Convenience aliases matching the spec. Prefer [AppPalette.of] in widgets.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0F3D3A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFF0F766E);
  static const Color background = Color(0xFFF3F6F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF10211F);
  static const Color textSecondary = Color(0xFF4B5F5C);
  static const Color success = Color(0xFF047857);
  static const Color warning = Color(0xFFC2410C);
  static const Color error = Color(0xFFDC2626);
  static const Color border = Color(0xFFD7E2DF);
}
