import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_colors.dart';

/// Semantic colors that change between light and dark mode.
///
/// Read them with `context.palette` instead of hardcoding colors in widgets.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color primary;
  final Color onPrimary; // text and icons on primary
  final Color primarySoft; // tinted backgrounds: selected rows, chips, banners
  final Color onPrimarySoft;
  final Color primaryDisabled;

  final Color background; // screen background
  final Color authBackground; // sign in / sign up background
  final Color surface; // cards, app bars, sheets, inputs
  final Color surfaceMuted; // search fields, segmented controls, code boxes
  final Color surfaceRaised; // selected segment inside a muted surface

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textHint;

  final Color border; // card and input outlines
  final Color cardBorder; // outline of settings cards against the page
  final Color divider; // dividers, sheet handles, inactive dots

  final Color danger; // destructive actions, e.g. sign out
  final Color dangerSoft;
  final Color error; // form validation
  final Color badge; // unread counts
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;

  final Color shadow;

  final Color segmentLabel; // unselected segmented-control labels
  final Color segmentSelectedBorder; // outline of the selected segment

  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.primaryDisabled,
    required this.background,
    required this.authBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceRaised,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textHint,
    required this.border,
    required this.cardBorder,
    required this.divider,
    required this.danger,
    required this.dangerSoft,
    required this.error,
    required this.badge,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.shadow,
    required this.segmentLabel,
    required this.segmentSelectedBorder,
  });

  static const light = AppPalette(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primarySoft: Color(0xFFEEF0FC),
    onPrimarySoft: Color(0xFF4338CA),
    primaryDisabled: Color(0xFFC7C9F2),
    background: AppColors.background,
    authBackground: AppColors.lightWhite,
    surface: AppColors.white,
    surfaceMuted: Color(0xFFEEF0F4),
    surfaceRaised: AppColors.white,
    textPrimary: Color(0xFF111729),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    textHint: Color(0xFF94A3B8),
    border: Color(0xFFE5E7EB),
    cardBorder: Color(0xFFCBD5E1),
    divider: Color(0xFFE2E8F0),
    danger: AppColors.danger,
    dangerSoft: Color(0xFFFEE2E2),
    error: Colors.red,
    badge: Color(0xFFD32F2F),
    success: Color(0xFF2F855A),
    successSoft: Color(0xFFDCFCE7),
    warning: Color(0xFF92400E),
    warningSoft: Color(0xFFFEF3C7),
    shadow: Color(0x1A000000),
    segmentLabel: Color(0xFF475569),
    segmentSelectedBorder: Color(0xFFCBD5E1),
  );

  static const dark = AppPalette(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primarySoft: Color(0xFF26264A),
    onPrimarySoft: Color(0xFFC4C1FF),
    primaryDisabled: Color(0xFF3B3A66),
    background: Color(0xFF0E131D),
    authBackground: Color(0xFF0E131D),
    surface: Color(0xFF181F2C),
    surfaceMuted: Color(0xFF232B3A),
    surfaceRaised: Color(0xFF364052),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    textHint: Color(0xFF64748B),
    border: Color(0xFF2A3342),
    cardBorder: Color(0xFF2A3342),
    divider: Color(0xFF334155),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3B1B1F),
    error: Color(0xFFEF5350),
    badge: Color(0xFFE53935),
    success: Color(0xFF4ADE80),
    successSoft: Color(0xFF14321F),
    warning: Color(0xFFFCD34D),
    warningSoft: Color(0xFF3A2E12),
    shadow: Color(0x66000000),
    segmentLabel: Color(0xFF94A3B8),
    segmentSelectedBorder: Color(0x00000000),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primarySoft: l(primarySoft, other.primarySoft),
      onPrimarySoft: l(onPrimarySoft, other.onPrimarySoft),
      primaryDisabled: l(primaryDisabled, other.primaryDisabled),
      background: l(background, other.background),
      authBackground: l(authBackground, other.authBackground),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      textHint: l(textHint, other.textHint),
      border: l(border, other.border),
      cardBorder: l(cardBorder, other.cardBorder),
      divider: l(divider, other.divider),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      error: l(error, other.error),
      badge: l(badge, other.badge),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      shadow: l(shadow, other.shadow),
      segmentLabel: l(segmentLabel, other.segmentLabel),
      segmentSelectedBorder: l(
        segmentSelectedBorder,
        other.segmentSelectedBorder,
      ),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
