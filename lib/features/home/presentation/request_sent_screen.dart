import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

/// Shown after asking to join a space: the pending request and what happens
/// next.
class RequestSentScreen extends StatelessWidget {
  final Space space;
  final String? note;
  final VoidCallback onJoinAnother;

  const RequestSentScreen({
    super.key,
    required this.space,
    this.note,
    required this.onJoinAnother,
  });

  @override
  Widget build(BuildContext context) {
    final note = this.note;

    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: context.palette.warningSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.schedule,
                        size: 32,
                        color: context.palette.warning,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppConstants.requestSent,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: context.palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${space.name}'s ${AppConstants.requestSentBody}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: context.palette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _SpaceCard(space: space, note: note),
                    const SizedBox(height: 28),
                    const _Step(
                      state: _StepState.done,
                      title: AppConstants.inviteAccepted,
                      subtitle: AppConstants.justNow,
                    ),
                    const _Step(
                      state: _StepState.current,
                      title: AppConstants.waitingForAdmin,
                      subtitle: AppConstants.usuallyWithinADay,
                    ),
                    const _Step(
                      state: _StepState.upcoming,
                      title: AppConstants.accessToChannels,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  CustomButton(
                    label: AppConstants.done,
                    isBackgroundColor: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: onJoinAnother,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.palette.textPrimary,
                        backgroundColor: context.palette.surface,
                        side: BorderSide(color: context.palette.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text(AppConstants.joinAnotherSpace),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpaceCard extends StatelessWidget {
  final Space space;
  final String? note;

  const _SpaceCard({required this.space, this.note});

  @override
  Widget build(BuildContext context) {
    final note = this.note;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: space.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    space.initial,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.palette.textPrimary,
                        ),
                      ),
                      Text(
                        space.typeLabel,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                RoleChip(role: space.role, status: SpaceStatus.pending),
              ],
            ),
          ),
          if (note != null) ...[
            Divider(height: 1, thickness: 1, color: context.palette.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.yourNote,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: context.palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, upcoming }

class _Step extends StatelessWidget {
  final _StepState state;
  final String title;
  final String? subtitle;

  const _Step({required this.state, required this.title, this.subtitle});

  Widget _marker(BuildContext context) => switch (state) {
    _StepState.done => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: context.palette.successSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.check, size: 18, color: context.palette.success),
    ),
    _StepState.current => Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.palette.warningSoft,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: context.palette.warning,
          shape: BoxShape.circle,
        ),
      ),
    ),
    _StepState.upcoming => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: context.palette.border, width: 2),
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final upcoming = state == _StepState.upcoming;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: subtitle == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: _marker(context),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: upcoming
                        ? context.palette.textMuted
                        : context.palette.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: context.palette.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
