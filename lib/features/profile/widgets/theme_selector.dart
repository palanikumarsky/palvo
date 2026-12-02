import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';

/// Theme row with a full-width System / Light / Dark segmented control.
/// A raised pill slides behind the selected segment.
class ThemeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  const ThemeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const _options = [
    (ThemeMode.system, AppConstants.themeSystem, LucideIcons.smartphone),
    (ThemeMode.light, AppConstants.themeLight, LucideIcons.sun),
    (ThemeMode.dark, AppConstants.themeDark, LucideIcons.moon),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedIndex = _options.indexWhere((o) => o.$1 == value);
    final icon = _options[selectedIndex].$3;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                // Shows the selected mode, cross-fading when it changes.
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    icon,
                    key: ValueKey(icon),
                    size: 18,
                    color: palette.iconOnPrimarySoft,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppConstants.theme,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            // 40px segments inside 4px padding.
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  // -1, 0, 1 for the three segments.
                  alignment: Alignment(selectedIndex - 1.0, 0),
                  child: FractionallySizedBox(
                    widthFactor: 1 / _options.length,
                    heightFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.surfaceRaised,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F111827),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (mode, label, _) in _options)
                      Expanded(
                        child: _Segment(
                          label: label,
                          selected: mode == value,
                          onTap: () => onChanged(mode),
                        ),
                      ),
                  ],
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
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          // Merged into the inherited style: AnimatedDefaultTextStyle replaces
          // it outright, which would drop the app font for Roboto.
          style: DefaultTextStyle.of(context).style.merge(
            TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? palette.textPrimary : palette.segmentLabel,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
