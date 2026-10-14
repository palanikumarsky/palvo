import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';

/// Theme row with System / Light / Dark tabs. The selected tab is tinted
/// and underlined, and the subtitle describes the current choice.
class ThemeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  const ThemeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const _options = [
    (ThemeMode.system, AppConstants.themeSystem, Icons.smartphone_outlined),
    (ThemeMode.light, AppConstants.themeLight, Icons.light_mode_outlined),
    (ThemeMode.dark, AppConstants.themeDark, Icons.dark_mode_outlined),
  ];

  static String _hintFor(ThemeMode mode) => switch (mode) {
    ThemeMode.system => AppConstants.themeSystemHint,
    ThemeMode.light => AppConstants.themeLightHint,
    ThemeMode.dark => AppConstants.themeDarkHint,
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.theme,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    _hintFor(value),
                    key: ValueKey(value),
                    style: TextStyle(fontSize: 14, color: palette.textMuted),
                  ),
                ),
              ],
            ),
          ),
          for (final (mode, label, icon) in _options)
            _Tab(
              label: label,
              icon: icon,
              selected: mode == value,
              onTap: () => onChanged(mode),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.accent : palette.segmentLabel;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Unselected tabs keep a transparent bar so the row height
              // doesn't shift when the selection moves.
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 2.5,
                decoration: BoxDecoration(
                  color: selected
                      ? palette.accent
                      : palette.accent.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
