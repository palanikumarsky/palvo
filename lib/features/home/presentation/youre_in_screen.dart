import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/auth/widgets/auth_header.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';

/// Screen 05. Shown when an admin verifies the user's request to join
/// [space]: who verified them and where to start.
class YoureInScreen extends StatelessWidget {
  final Space space;
  final String? verifiedBy;

  /// The space's channels, for the "Start here" rows and #general.
  final Future<List<Channel>> channels;
  final String? generalChannelId;
  final ValueChanged<Channel> onOpenChannel;
  final VoidCallback onSeeAll;

  const YoureInScreen({
    super.key,
    required this.space,
    this.verifiedBy,
    required this.channels,
    this.generalChannelId,
    required this.onOpenChannel,
    required this.onSeeAll,
  });

  Channel? _general(List<Channel> channels) =>
      channels.where((c) => c.id == generalChannelId).firstOrNull ??
      channels.where((c) => c.name == 'general').firstOrNull;

  /// #general first, then the announcement channels.
  List<Channel> _startHere(List<Channel> channels) {
    final general = _general(channels);
    return [
      ?general,
      ...channels.where(
        (c) => c.adminsOnlyPost && !c.isPrivate && c != general,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = currentUserNameOf(context)?.trim().split(' ').first;
    const bold = TextStyle(fontWeight: FontWeight.w700);

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          AuthBackdrop(color: palette.mint),
          SafeArea(
            child: FutureBuilder<List<Channel>>(
              future: channels,
              builder: (context, snapshot) {
                final loaded = snapshot.data ?? const <Channel>[];
                final general = _general(loaded);
                final rows = _startHere(loaded);
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(
                              icon: LucideIcons.shieldCheck,
                              size: 56,
                              background: palette.successSoft,
                              foreground: palette.success,
                            ),
                            const SizedBox(height: 24),
                            Headline(
                              name == null || name.isEmpty
                                  ? AppConstants.youreIn
                                  : '${AppConstants.youreIn}, $name',
                            ),
                            const SizedBox(height: 8),
                            Text.rich(
                              TextSpan(
                                children: [
                                  if (verifiedBy != null) ...[
                                    TextSpan(
                                      text: verifiedBy,
                                      style: bold.copyWith(
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    const TextSpan(text: ' verified you in '),
                                  ] else
                                    const TextSpan(
                                      text: "You've been verified in ",
                                    ),
                                  TextSpan(
                                    text: space.name,
                                    style: bold.copyWith(
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: AppConstants.youreInBody,
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: palette.textMuted,
                              ),
                            ),
                            if (rows.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              ProfileSection(
                                title: AppConstants.startHere,
                                children: [
                                  for (final channel in rows)
                                    _StartRow(
                                      channel: channel,
                                      onTap: () => onOpenChannel(channel),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Column(
                        children: [
                          CustomButton.primary(
                            label: AppConstants.openGeneral,
                            isLoading:
                                snapshot.connectionState !=
                                ConnectionState.done,
                            onPressed: general == null
                                ? null
                                : () => onOpenChannel(general),
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            label: AppConstants.seeAllChannels,
                            height: 50,
                            onPressed: onSeeAll,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A channel with a tinted icon tile, what it's for, and a chevron.
class _StartRow extends StatelessWidget {
  final Channel channel;
  final VoidCallback onTap;

  const _StartRow({required this.channel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            IconTile(
              icon: channel.adminsOnlyPost
                  ? LucideIcons.megaphone
                  : LucideIcons.hash,
              size: 36,
              background: palette.primarySoft,
              foreground: palette.accent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    channel.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    channel.adminsOnlyPost
                        ? AppConstants.announcementsHint
                        : AppConstants.generalHint,
                    style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: palette.textMuted),
          ],
        ),
      ),
    );
  }
}
