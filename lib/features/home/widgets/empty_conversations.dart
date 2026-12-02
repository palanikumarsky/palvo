import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/icon_tile.dart';

/// Empty state for the direct messages section, with a call to action
/// that starts a new conversation.
class EmptyConversations extends StatelessWidget {
  final VoidCallback onStart;

  const EmptyConversations({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        children: [
          IconTile(
            icon: LucideIcons.messageCircle,
            size: 48,
            background: palette.primarySoft,
            foreground: palette.accent,
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.noConversations,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.noConversationsHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: palette.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onStart,
            style: TextButton.styleFrom(
              backgroundColor: palette.primarySoft,
              foregroundColor: palette.accent,
              minimumSize: const Size(44, 44),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(LucideIcons.plus, size: 18),
            label: const Text(AppConstants.startConversation),
          ),
        ],
      ),
    );
  }
}
