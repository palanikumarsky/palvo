import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';

enum BannerTone { indigo, muted, error }

/// Tinted info card with a leading icon, e.g. the invite-only notice or
/// the password help under Sign in.
class CustomBanner extends StatelessWidget {
  final String message;
  final IconData icon;
  final BannerTone tone;

  /// Optional rich text in place of [message], e.g. with bold channel names.
  final InlineSpan? rich;

  const CustomBanner({
    super.key,
    required this.message,
    this.icon = LucideIcons.lock,
    this.tone = BannerTone.indigo,
    this.rich,
  });

  const CustomBanner.error({super.key, required this.message})
    : icon = LucideIcons.circleAlert,
      tone = BannerTone.error,
      rich = null;

  const CustomBanner.muted({
    super.key,
    required this.message,
    this.icon = LucideIcons.info,
  }) : tone = BannerTone.muted,
       rich = null;

  /// Kept for older call sites.
  bool get isError => tone == BannerTone.error;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (background, foreground) = switch (tone) {
      BannerTone.indigo => (palette.primarySoft, palette.onPrimarySoft),
      BannerTone.muted => (palette.surfaceMuted, palette.textMuted),
      BannerTone.error => (palette.dangerSoft, palette.danger),
    };
    final style = TextStyle(fontSize: 13.5, height: 1.45, color: foreground);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // icon on first line
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: foreground),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: rich != null
                ? Text.rich(rich!, style: style)
                : Text(message, style: style),
          ),
        ],
      ),
    );
  }
}
