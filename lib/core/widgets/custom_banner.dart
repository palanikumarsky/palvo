import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

class CustomBanner extends StatelessWidget {
  final String message;
  final IconData icon;

  const CustomBanner({
    super.key,
    required this.message,
    this.icon = Icons.lock_outline,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.primarySoft, // light indigo background
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start, // icon aligns with first line
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.lock_outline,
              size: 16,
              color: palette.onPrimarySoft,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            // lets text wrap to 2 lines
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                height: 1.5, // line spacing
                color: palette.onPrimarySoft, // dark indigo text
              ),
            ),
          ),
        ],
      ),
    );
  }
}
