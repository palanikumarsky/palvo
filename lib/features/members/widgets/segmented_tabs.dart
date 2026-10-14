import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/theme/app_colors.dart';

class SegmentedTab {
  final String label;

  /// Shown as an orange count badge after the label when > 0.
  final int badgeCount;

  /// Plain trailing text, e.g. a total.
  final String? trailing;

  const SegmentedTab({required this.label, this.badgeCount = 0, this.trailing});
}

/// Full-width pill tabs: white selected segment on a grey track.
class SegmentedTabs extends StatelessWidget {
  final List<SegmentedTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SegmentedTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? context.palette.surfaceRaised
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: i == selectedIndex
                        ? [
                            BoxShadow(
                              color: context.palette.shadow,
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: _TabLabel(tab: tabs[i], selected: i == selectedIndex),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  final SegmentedTab tab;
  final bool selected;

  const _TabLabel({required this.tab, required this.selected});

  @override
  Widget build(BuildContext context) {
    final trailing = tab.trailing;
    final text = trailing == null ? tab.label : '${tab.label} $trailing';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: selected
                  ? context.palette.textPrimary
                  : context.palette.textMuted,
            ),
          ),
        ),
        if (tab.badgeCount > 0) ...[
          const SizedBox(width: 8),
          Container(
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.palette.badge,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${tab.badgeCount}',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
