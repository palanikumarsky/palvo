import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Full-width button. Primary ([isBackgroundColor]) is filled indigo with a
/// tinted shadow; secondary is outlined on the surface.
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isBackgroundColor;

  /// Shows a spinner instead of the label and disables the button.
  final bool isLoading;

  /// Optional icon before the label.
  final IconData? icon;

  /// Optional icon after the label, e.g. an arrow on "Sign in".
  final IconData? trailingIcon;

  final double height;

  /// Fills the available width. Off for buttons sized by their row.
  final bool expand;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isBackgroundColor = false,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.height = 56,
    this.expand = true,
  });

  const CustomButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.height = 56,
    this.expand = true,
  }) : isBackgroundColor = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final primary = isBackgroundColor;
    final enabled = onPressed != null && !isLoading;
    final foreground = primary ? palette.onPrimary : palette.textPrimary;
    final radius = BorderRadius.circular(height >= 52 ? 16 : 14);

    final Widget content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primary ? palette.onPrimary : palette.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: height >= 52 ? 16 : 15,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18, color: foreground),
              ],
            ],
          );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      // A disabled primary keeps its colour but fades; the spinner doesn't.
      opacity: enabled || isLoading ? 1 : 0.5,
      child: Container(
        width: expand ? double.infinity : null,
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: primary && enabled
              ? [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: primary ? palette.primary : palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: primary
                ? BorderSide.none
                : BorderSide(color: palette.border, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
