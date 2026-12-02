import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Draws a 4px indigo ring around [child] while anything inside it has
/// focus, e.g. a text field.
class FocusGlow extends StatefulWidget {
  final Widget child;
  final double radius;

  /// Red ring instead of indigo, for a field showing an error.
  final bool error;

  const FocusGlow({
    super.key,
    required this.child,
    this.radius = 14,
    this.error = false,
  });

  @override
  State<FocusGlow> createState() => _FocusGlowState();
}

class _FocusGlowState extends State<FocusGlow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = widget.error ? palette.error : palette.primary;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              // Fade the same hue so the ring doesn't flash grey.
              color: color.withValues(alpha: _focused ? 0.18 : 0),
              spreadRadius: 4,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
