import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_colors.dart';

/// Monospace style for invite codes like 7FK2-X9QM-TP4H.
const inviteCodeTextStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w600,
  letterSpacing: 2,
  color: Color(0xFF111729),
  fontFamily: 'monospace',
  fontFamilyFallback: ['Menlo', 'Courier'],
);

/// Rounded input used by the space forms. White unless [fillColor] is given.
InputDecoration filledInputDecoration({
  String? hint,
  Color fillColor = AppColors.white,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? errorText,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
    filled: true,
    fillColor: fillColor,
    prefixIcon: prefixIcon,
    prefixIconConstraints: const BoxConstraints(minWidth: 48),
    suffixIcon: suffixIcon,
    errorText: errorText,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    enabledBorder: border(const Color(0xFFE5E7EB)),
    focusedBorder: border(AppColors.primary, 2),
    errorBorder: border(Colors.red),
    focusedErrorBorder: border(Colors.red, 2),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (suffix != null)
              TextSpan(
                text: ' $suffix',
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF64748B),
                ),
              ),
          ],
        ),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF111729),
        ),
      ),
    );
  }
}
