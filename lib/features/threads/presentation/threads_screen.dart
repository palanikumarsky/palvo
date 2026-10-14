import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';

/// Threads tab. The feature is still being built, so this explains what's
/// coming instead of showing an empty list.
// TODO: replace with the real threads list.
class ThreadsScreen extends StatelessWidget {
  const ThreadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: Text(
          AppConstants.threads,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: context.palette.textPrimary,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: context.palette.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.forum_outlined,
                  size: 44,
                  color: context.palette.primary,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.palette.warningSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppConstants.comingSoon,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.palette.warning,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppConstants.threadsComingTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppConstants.threadsComingBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: context.palette.textMuted,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.palette.border),
                ),
                child: const Column(
                  children: [
                    _Point(
                      icon: Icons.reply_outlined,
                      text: AppConstants.threadsPointReplies,
                    ),
                    SizedBox(height: 14),
                    _Point(
                      icon: Icons.notifications_none,
                      text: AppConstants.threadsPointFollow,
                    ),
                    SizedBox(height: 14),
                    _Point(
                      icon: Icons.mark_chat_unread_outlined,
                      text: AppConstants.threadsPointUnread,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Point({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: context.palette.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: context.palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
