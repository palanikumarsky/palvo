import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Monospace style for invite codes like 7FK2-X9QM-TP4H. Takes its color
/// from the surrounding theme.
const inviteCodeTextStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w600,
  letterSpacing: 2,
  fontFamily: 'monospace',
  fontFamilyFallback: ['Menlo', 'Courier'],
);

/// Rounded input used by the space forms. Surface colored unless [fillColor]
/// is given.
InputDecoration filledInputDecoration(
  BuildContext context, {
  String? hint,
  Color? fillColor,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? errorText,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  final palette = context.palette;
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: palette.textHint),
    filled: true,
    fillColor: fillColor ?? palette.surface,
    prefixIcon: prefixIcon,
    prefixIconConstraints: const BoxConstraints(minWidth: 48),
    suffixIcon: suffixIcon,
    errorText: errorText,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    enabledBorder: border(palette.border),
    focusedBorder: border(palette.primary, 2),
    errorBorder: border(palette.error),
    focusedErrorBorder: border(palette.error, 2),
    errorMaxLines: 2,
  );
}

/// Bold field label with an optional muted suffix, e.g. "(optional)".
class FieldLabel extends StatelessWidget {
  final String text;
  final String? suffix;

  const FieldLabel(this.text, {super.key, this.suffix});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
      ),
    );
  }
}
