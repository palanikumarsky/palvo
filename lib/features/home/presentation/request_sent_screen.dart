import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/auth/widgets/auth_header.dart';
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
    final palette = context.palette;
    final note = this.note;

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          AuthBackdrop(color: palette.amber),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(
                          icon: LucideIcons.clock,
                          size: 56,
                          background: palette.warningSoft,
                          foreground: palette.warning,
                        ),
                        const SizedBox(height: 24),
                        Headline(
                          AppConstants.requestSent,
                          subtitle:
                              "${space.name}'s ${AppConstants.requestSentBody}",
                        ),
                        const SizedBox(height: 24),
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
                          last: true,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    children: [
                      CustomButton.primary(
                        label: AppConstants.done,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: AppConstants.joinAnotherSpace,
                        height: 50,
                        onPressed: onJoinAnother,
                      ),
                    ],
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

class _SpaceCard extends StatelessWidget {
  final Space space;
  final String? note;

  const _SpaceCard({required this.space, this.note});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final note = this.note;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SpaceAvatar(space: space, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        space.typeLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.textMuted,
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
            Divider(height: 1, thickness: 1, color: palette.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.yourNote,
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: palette.textPrimary,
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

/// One row of the progress timeline. Rows are joined by a line from each
/// marker down to the next one.
class _Step extends StatelessWidget {
  final _StepState state;
  final String title;
  final String? subtitle;
  final bool last;

  const _Step({
    required this.state,
    required this.title,
    this.subtitle,
    this.last = false,
  });

  static const _markerSize = 26.0;

  Widget _marker(AppPalette palette) => switch (state) {
    _StepState.done => Container(
      width: _markerSize,
      height: _markerSize,
      decoration: BoxDecoration(
        color: palette.successSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(LucideIcons.check, size: 14, color: palette.success),
    ),
    _StepState.current => Container(
      width: _markerSize,
      height: _markerSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.warningSoft,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: palette.amber, shape: BoxShape.circle),
      ),
    ),
    _StepState.upcoming => Container(
      width: _markerSize,
      height: _markerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: palette.border, width: 1.5),
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subtitle = this.subtitle;
    final upcoming = state == _StepState.upcoming;
    // The line below a done step is mint; later lines are neutral.
    final lineColor = state == _StepState.done
        ? palette.mint.withValues(alpha: 0.6)
        : palette.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _markerSize,
            child: Column(
              children: [
                _marker(palette),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: upcoming ? FontWeight.w500 : FontWeight.w700,
                      color: upcoming ? palette.textMuted : palette.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
