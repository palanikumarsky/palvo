import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Surface card: 20 radius, 1px line and a soft shadow (none in dark mode,
/// where the palette's shadow is transparent).
///
/// The card is a Material, so ink splashes from rows inside it paint on the
/// card and are clipped to its corners.
class AppCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// Off for cards that should sit flat, e.g. fully read threads.
  final bool elevated;
  final Color? color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.onTap,
    this.elevated = true,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? palette.border),
    );
    Widget content = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    if (onTap != null) content = InkWell(onTap: onTap, child: content);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: color ?? palette.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: double.infinity, child: content),
      ),
    );
  }
}
