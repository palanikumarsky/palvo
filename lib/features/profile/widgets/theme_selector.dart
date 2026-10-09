import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/constants/app_constants.dart';

/// Theme row with a System / Light / Dark segmented control.
class ThemeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  const ThemeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const _options = [
    (ThemeMode.system, AppConstants.themeSystem),
    (ThemeMode.light, AppConstants.themeLight),
    (ThemeMode.dark, AppConstants.themeDark),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
      child: Row(
        children: [
          const Icon(
            Icons.dark_mode_outlined,
            size: 24,
            color: Color(0xFF111729),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              AppConstants.theme,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111729),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF0F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (mode, label) in _options)
                  _Segment(
                    label: label,
                    selected: mode == value,
                    onTap: () => onChanged(mode),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF111729) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
