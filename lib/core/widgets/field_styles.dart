import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// The system monospace font for invite and setup codes like 7FK2-X9QM-TP4H.
/// Takes its colour from the surrounding theme.
const inviteCodeTextStyle = TextStyle(
  fontFamily: 'monospace',
  fontFamilyFallback: ['Menlo', 'Courier'],
  fontSize: 16,
  fontWeight: FontWeight.w600,
  letterSpacing: 2,
);

/// Rounded input: 14 radius, 1.5px border, surface fill unless [fillColor]
/// is given. Wrap the field in a FocusGlow for the focus ring.
///
/// [forceError] draws the red border without error text, for errors shown
/// outside the field. Validator messages are hidden the same way when
/// [hideErrorText] is set.
InputDecoration filledInputDecoration(
  BuildContext context, {
  String? hint,
  Color? fillColor,
  Widget? prefixIcon,
  Widget? prefix,
  Widget? suffixIcon,
  String? errorText,
  bool forceError = false,
  bool hideErrorText = true,
  Color? borderColor,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: 1.5),
  );

  final palette = context.palette;
  final idle = forceError ? palette.error : (borderColor ?? palette.border);
  final focused = forceError ? palette.error : (borderColor ?? palette.primary);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 15, color: palette.textHint),
    filled: true,
    fillColor: fillColor ?? palette.surface,
    prefixIcon: prefixIcon,
    prefix: prefix,
    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    suffixIcon: suffixIcon,
    errorText: errorText,
    errorStyle: hideErrorText && errorText == null
        ? const TextStyle(fontSize: 0, height: 0)
        : TextStyle(fontSize: 12.5, color: palette.error),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(idle),
    enabledBorder: border(idle),
    focusedBorder: border(focused),
    disabledBorder: border(palette.border),
    errorBorder: border(palette.error),
    focusedErrorBorder: border(palette.error),
    errorMaxLines: 2,
  );
}

/// 14/600 field label with an optional muted suffix, e.g. "(optional)".
class FieldLabel extends StatelessWidget {
  final String text;
  final String? suffix;

  const FieldLabel(this.text, {super.key, this.suffix});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (suffix != null)
              TextSpan(
                text: ' $suffix',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  color: palette.textMuted,
                ),
              ),
          ],
        ),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
      ),
    );
  }
}

enum _MessageTone { helper, error, success }

/// The small line under a field: muted help, a red error with an alert
/// icon, or a mint rule that has been met.
class FieldMessage extends StatelessWidget {
  final String text;
  final _MessageTone _tone;

  /// Optional icon for a helper line, e.g. an info circle.
  final IconData? icon;

  const FieldMessage(this.text, {super.key, this.icon})
    : _tone = _MessageTone.helper;

  const FieldMessage.error(this.text, {super.key})
    : _tone = _MessageTone.error,
      icon = null;

  const FieldMessage.success(this.text, {super.key})
    : _tone = _MessageTone.success,
      icon = null;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (IconData? icon, Color color) = switch (_tone) {
      _MessageTone.helper => (this.icon, palette.textMuted),
      _MessageTone.error => (LucideIcons.circleAlert, palette.error),
      _MessageTone.success => (LucideIcons.check, palette.success),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                fontWeight: _tone == _MessageTone.success
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
