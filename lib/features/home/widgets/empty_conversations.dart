import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';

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
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.chat_outlined, size: 22, color: palette.primary),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.noConversations,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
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
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onStart,
            style: TextButton.styleFrom(
              backgroundColor: palette.primarySoft,
              foregroundColor: palette.onPrimarySoft,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: const Icon(Icons.add, size: 20),
            label: const Text(AppConstants.startConversation),
          ),
        ],
      ),
    );
  }
}
