import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// In the wide layout, keeps a phone-shaped screen (lists, forms) to a
/// readable column in the middle of the content pane, like palvo-web's
/// pages. Does nothing on narrow screens.
class ReadableWidth extends StatelessWidget {
  static const double maxWidth = 760;

  final Widget child;

  const ReadableWidth({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!context.isWideLayout) return child;
    return ColoredBox(
      color: context.palette.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
