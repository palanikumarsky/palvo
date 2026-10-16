import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Uppercase section label followed by a rounded white card.
/// Children are separated by dividers. An optional [action] sits at the
/// right end of the label row.
class ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? action;

  const ProfileSection({
    super.key,
    required this.title,
    required this.children,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: context.palette.textMuted,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
        // A Material, not a decorated Container, so row ink splashes paint
        // on the card instead of underneath its background.
        Material(
          color: context.palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: context.palette.cardBorder),
          ),
          // Clip so row ink splashes respect the rounded corners.
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.palette.border,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
