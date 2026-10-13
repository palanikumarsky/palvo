import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';

/// Thin rule with a centered day label, e.g. "Today".
class DayDivider extends StatelessWidget {
  final String label;

  const DayDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(thickness: 1, color: Color(0xFFE2E8F0)),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// Red rule marking where unread messages start.
class NewMessagesDivider extends StatelessWidget {
  const NewMessagesDivider({super.key});

  static const _red = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Expanded(child: Divider(thickness: 1, color: _red)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              AppConstants.newMessages,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _red,
              ),
            ),
          ),
          SizedBox(width: 32, child: Divider(thickness: 1, color: _red)),
        ],
      ),
    );
  }
}
