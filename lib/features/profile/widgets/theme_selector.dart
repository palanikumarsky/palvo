import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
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

  static IconData _iconFor(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
    ThemeMode.system => Icons.brightness_auto_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: RotationTransition(
                turns: Tween(begin: -0.25, end: 0.0).animate(animation),
                child: child,
              ),
            ),
            child: Icon(
              _iconFor(value),
              key: ValueKey(value),
              size: 24,
              color: context.palette.textPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              AppConstants.theme,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: context.palette.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: context.palette.surfaceMuted,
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
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? palette.surfaceRaised : null,
          borderRadius: BorderRadius.circular(8),
          // Unselected segments keep an invisible border so the width
          // doesn't shift by a pixel when the selection moves.
          border: Border.all(
            color: selected
                ? palette.segmentSelectedBorder
                : palette.segmentSelectedBorder.withValues(alpha: 0),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: palette.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: selected ? palette.textPrimary : palette.segmentLabel,
          ),
        ),
      ),
    );
  }
}
