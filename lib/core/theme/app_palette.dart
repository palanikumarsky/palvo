import 'package:material_ui/material_ui.dart';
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
  final Color success; // success text, e.g. "Following"
  final Color successSoft;
  final Color mint; // success fills: rings, valid borders, check badges
  final Color warning; // pending text
  final Color warningSoft;
  final Color amber; // pending fills: counts, dots

  final Color shadow;

  final Color segmentLabel; // unselected segmented-control labels
  final Color
  iconOnPrimarySoft; // icons on primarySoft tiles, e.g. settings rows
  final Color dangerTile; // background of destructive icon tiles, e.g. sign out
  final Color accent; // selected tab labels and indicators on a surface

  // The dark navigation sidebar of the wide (web/desktop) layout.
  final Color sidebar;
  final Color sidebarHover; // hovered and selected rows
  final Color sidebarText;
  final Color sidebarMuted; // section headings, icons, secondary lines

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
    required this.mint,
    required this.warning,
    required this.warningSoft,
    required this.amber,
    required this.shadow,
    required this.segmentLabel,
    required this.iconOnPrimarySoft,
    required this.dangerTile,
    required this.accent,
    required this.sidebar,
    required this.sidebarHover,
    required this.sidebarText,
    required this.sidebarMuted,
  });

  // Values from the October 2026 redesign spec ("Colour, shape and spacing").
  static const light = AppPalette(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    primarySoft: Color(0xFFEEF0FF),
    onPrimarySoft: Color(0xFF4338CA),
    primaryDisabled: Color(0xFFC7C9F2),
    background: AppColors.background,
    authBackground: AppColors.background,
    surface: AppColors.white,
    surfaceMuted: Color(0xFFF1F2F7),
    surfaceRaised: AppColors.white,
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF374151),
    textMuted: Color(0xFF6B7280),
    textHint: Color(0xFF9CA3AF),
    border: Color(0xFFE7E8EF),
    cardBorder: Color(0xFFE7E8EF),
    divider: Color(0xFFE7E8EF),
    danger: AppColors.danger,
    dangerSoft: Color(0xFFFEE2E2),
    error: AppColors.danger,
    badge: Color(0xFFEF4444),
    success: Color(0xFF047857),
    successSoft: Color(0xFFD1FAE5),
    mint: AppColors.mint,
    warning: Color(0xFF92400E),
    warningSoft: Color(0xFFFEF3C7),
    amber: AppColors.amber,
    shadow: Color(0x14111827),
    segmentLabel: Color(0xFF6B7280),
    iconOnPrimarySoft: Color(0xFF4338CA),
    dangerTile: Color(0xFFFEE2E2),
    accent: AppColors.primary,
    // Same in both modes as palvo-web, apart from the darker dark sidebar.
    sidebar: Color(0xFF1E293B),
    sidebarHover: Color(0xFF334155),
    sidebarText: Color(0xFFE2E8F0),
    sidebarMuted: Color(0xFF94A3B8),
  );

  static const dark = AppPalette(
    primary: Color(0xFF6366F1),
    onPrimary: AppColors.white,
    primarySoft: Color(0xFF23264A),
    onPrimarySoft: Color(0xFFC7CBFF),
    primaryDisabled: Color(0xFF34376A),
    background: Color(0xFF0B0D17),
    authBackground: Color(0xFF0B0D17),
    surface: Color(0xFF151826),
    surfaceMuted: Color(0xFF1C2033),
    surfaceRaised: Color(0xFF2A2F48),
    textPrimary: Color(0xFFF3F4F8),
    textSecondary: Color(0xFFC9CCD8),
    textMuted: Color(0xFF9096AB),
    textHint: Color(0xFF656B82),
    border: Color(0xFF262B40),
    cardBorder: Color(0xFF262B40),
    divider: Color(0xFF262B40),
    danger: Color(0xFFFCA5A5),
    dangerSoft: Color(0xFF3A1D24),
    error: Color(0xFFFCA5A5),
    badge: Color(0xFFEF4444),
    success: Color(0xFF6EE7B7),
    successSoft: Color(0xFF12302A),
    mint: AppColors.mint,
    warning: Color(0xFFFCD34D),
    warningSoft: Color(0xFF3A2E12),
    amber: AppColors.amber,
    // Cards have no shadow in dark mode.
    shadow: Color(0x00000000),
    segmentLabel: Color(0xFF9096AB),
    iconOnPrimarySoft: Color(0xFFA5B4FC),
    dangerTile: Color(0xFF3A1518),
    accent: Color(0xFF818CF8),
    sidebar: Color(0xFF0B1220),
    sidebarHover: Color(0xFF1E293B),
    sidebarText: Color(0xFFE2E8F0),
    sidebarMuted: Color(0xFF94A3B8),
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
      mint: l(mint, other.mint),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      amber: l(amber, other.amber),
      shadow: l(shadow, other.shadow),
      segmentLabel: l(segmentLabel, other.segmentLabel),
      iconOnPrimarySoft: l(iconOnPrimarySoft, other.iconOnPrimarySoft),
      dangerTile: l(dangerTile, other.dangerTile),
      accent: l(accent, other.accent),
      sidebar: l(sidebar, other.sidebar),
      sidebarHover: l(sidebarHover, other.sidebarHover),
      sidebarText: l(sidebarText, other.sidebarText),
      sidebarMuted: l(sidebarMuted, other.sidebarMuted),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
