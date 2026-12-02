import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

enum PillTone { indigo, mint, amber, red, neutral }

/// Fully rounded label, e.g. Pending, Owner, Unused, NEW.
class StatusPill extends StatelessWidget {
  final String label;
  final PillTone tone;
  final IconData? icon;

  /// Solid fill with white text instead of a tint, e.g. the NEW tag.
  final bool solid;

  const StatusPill({
    super.key,
    required this.label,
    this.tone = PillTone.neutral,
    this.icon,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (Color background, Color foreground) = switch (tone) {
      PillTone.indigo => (palette.primarySoft, palette.accent),
      PillTone.mint => (palette.successSoft, palette.success),
      PillTone.amber => (palette.warningSoft, palette.warning),
      PillTone.red => (palette.dangerSoft, palette.danger),
      PillTone.neutral => (palette.surfaceMuted, palette.textMuted),
    };
    final fill = solid
        ? switch (tone) {
            PillTone.indigo => palette.primary,
            PillTone.mint => palette.mint,
            PillTone.amber => palette.amber,
            PillTone.red => palette.badge,
            PillTone.neutral => palette.textMuted,
          }
        : background;
    final text = solid ? Colors.white : foreground;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: solid ? 7 : 10, vertical: 3),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: text),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: solid ? 10 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: solid ? 0.5 : 0,
              color: text,
            ),
          ),
        ],
      ),
    );
  }
}
