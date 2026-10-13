import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';

/// Threads tab. The feature is still being built, so this explains what's
/// coming instead of showing an empty list.
// TODO: replace with the real threads list.
class ThreadsScreen extends StatelessWidget {
  const ThreadsScreen({super.key});

  static const _text = Color(0xFF111729);
  static const _muted = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: const Text(
          AppConstants.threads,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: _text,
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
                decoration: const BoxDecoration(
                  color: Color(0xFFEEF0FC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.forum_outlined,
                  size: 44,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  AppConstants.comingSoon,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                AppConstants.threadsComingTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _text,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                AppConstants.threadsComingBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: _muted),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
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
        Icon(icon, size: 22, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Color(0xFF111729),
            ),
          ),
        ),
      ],
    );
  }
}
