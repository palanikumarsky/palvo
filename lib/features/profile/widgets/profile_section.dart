import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/app_card.dart';

/// 12px uppercase section header, e.g. CHANNELS. An optional [action] sits
/// at the right end, like "+ New".
class SectionLabel extends StatelessWidget {
  final String title;
  final Widget? action;

  const SectionLabel(this.title, {super.key, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: context.palette.textMuted,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Section header followed by a grouped card whose rows are separated by
/// dividers.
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
        SectionLabel(title, action: action),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.palette.divider,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
