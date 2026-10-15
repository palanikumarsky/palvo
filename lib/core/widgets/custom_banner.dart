import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

class CustomBanner extends StatelessWidget {
  final String message;
  final IconData icon;

  /// Red styling for errors, e.g. a failed sign-in.
  final bool isError;

  const CustomBanner({
    super.key,
    required this.message,
    this.icon = Icons.lock_outline,
    this.isError = false,
  });

  const CustomBanner.error({super.key, required this.message})
    : icon = Icons.error_outline,
      isError = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = isError ? palette.dangerSoft : palette.primarySoft;
    final foreground = isError ? palette.danger : palette.onPrimarySoft;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start, // icon aligns with first line
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: foreground),
          ),
          const SizedBox(width: 10),
          Expanded(
            // lets text wrap to 2 lines
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                height: 1.5, // line spacing
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
