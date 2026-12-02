import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Sheet header: a 20/800 title and a round close button.
class SheetTitle extends StatelessWidget {
  final String title;

  /// Defaults to popping the sheet with no result.
  final VoidCallback? onClose;

  const SheetTitle(this.title, {super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: palette.textPrimary,
            ),
          ),
        ),
        Material(
          color: palette.surfaceMuted,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onClose ?? () => Navigator.of(context).pop(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(LucideIcons.x, size: 18, color: palette.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
