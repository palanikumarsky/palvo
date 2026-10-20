import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/channel/presentation/chat_screen.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/new_message_screen.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/home/presentation/join_space_screen.dart';
import 'package:palvo/features/home/presentation/new_channel_screen.dart';
import 'package:palvo/features/home/presentation/new_space_screen.dart';
import 'package:palvo/features/home/presentation/request_sent_screen.dart';
import 'package:palvo/features/home/presentation/youre_in_screen.dart';
import 'package:palvo/features/home/widgets/channel_tile.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/presentation/members_screen.dart';
import 'package:palvo/features/home/widgets/direct_message_tile.dart';
import 'package:palvo/features/home/widgets/empty_conversations.dart';
import 'package:palvo/features/home/widgets/space_header.dart';
import 'package:palvo/features/home/widgets/space_switcher_sheet.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/member_verified.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';
import 'package:palvo/mock/fixtures/home.dart';
import 'package:palvo/mock/mock_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Space>> _spaces;
  Space? _selected;

  /// Join requests per space id, for the members badge. Cleared to refresh.
  final Map<String, Future<List<JoinRequest>>> _requests = {};

  /// Channels per space id, loaded when the space is first shown.
  final Map<String, Future<List<Channel>>> _channels = {};

  /// Live updates that may change the channels' unread counts.
  late final List<StreamSubscription<Object?>> _live;
  Timer? _reloadChannelsTimer;

  @override
  void initState() {
    super.initState();
    final repository = context.read<SpacesRepository>();
    _spaces = repository.getMySpaces();
    _live = [
      repository.conversationActivity.listen((_) => _reloadChannelsSoon()),
      repository.liveUpdatesResumed.listen((_) => _reloadChannelsSoon()),
      repository.memberVerified.listen(_onVerified),
    ];
  }

  @override
  void dispose() {
    _reloadChannelsTimer?.cancel();
    for (final sub in _live) {
      sub.cancel();
    }
    super.dispose();
  }

  /// One reload of the shown space's channels for a burst of updates. The
  /// list keeps showing the old counts until the new ones arrive.
  void _reloadChannelsSoon() {
    _reloadChannelsTimer?.cancel();
    _reloadChannelsTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(_channels.clear);
    });
  }

  /// A pending request was verified: refresh the spaces and show "You're
  /// in" for the new one.
  Future<void> _onVerified(MemberVerified event) async {
    final spaces = context.read<SpacesRepository>().getMySpaces();
    setState(() => _spaces = spaces);
    final Space? space;
    try {
      space = (await spaces).where((s) => s.id == event.spaceId).firstOrNull;
    } catch (_) {
      return; // The list shows its own error.
    }
    if (space == null || !mounted) return;

    void openSpace() {
      Navigator.of(context).pop(); // Close "You're in".
      setState(() => _selected = space);
    }

    await Navigator.of(context).push(
      _route<void>(
        YoureInScreen(
          space: space,
          verifiedBy: event.verifiedBy,
          channels: _channelsFor(space),
          generalChannelId: event.generalChannelId,
          onSeeAll: openSpace,
          onOpenChannel: (channel) {
            openSpace();
            _openChannel(space!, channel);
          },
        ),
      ),
    );
  }

  // Pending memberships can't be the current space.
  List<Space> _openable(List<Space> spaces) =>
      spaces.where((s) => s.status == SpaceStatus.verified).toList();

  Future<void> _showSpaceSwitcher(List<Space> spaces, Space current) async {
    final picked = await SpaceSwitcherSheet.show(
      context,
      spaces: spaces,
      current: current,
      // TODO: real per-space unread counts once the API provides them.
      unreadCounts: MockConfig.enabled ? mockSpaceUnreadCounts : const {},
      onJoinWithCode: () {
        Navigator.of(context).pop(); // close the switcher first
        _joinSpace();
      },
      onNewSpace: () {
        Navigator.of(context).pop();
        _createSpace();
      },
    );
    if (picked != null) setState(() => _selected = picked);
  }

  MaterialPageRoute<T> _route<T>(Widget screen, {bool dialog = false}) =>
      spacesRoute<T>(context, screen, fullscreenDialog: dialog);

  void _addSpace(Space space) {
    _spaces = _spaces.then((spaces) => [...spaces, space]);
  }

  Future<void> _createSpace() async {
    final created = await Navigator.of(
      context,
    ).push(_route<Space>(const NewSpaceScreen(), dialog: true));
    if (created == null || !mounted) return;

    setState(() {
      _addSpace(created);
      _selected = created;
    });
  }

  void _joinSpace() => Navigator.of(context).push(_joinRoute());

  // Join and "request sent" replace each other, so Done or back always
  // returns straight to home.
  Route<void> _joinRoute() => _route(
    JoinSpaceScreen(
      onRequested: (space, note) {
        // Pending spaces show in the switcher but can't be opened yet.
        setState(() => _addSpace(space));
        Navigator.of(context).pushReplacement(_requestSentRoute(space, note));
      },
    ),
  );

  Route<void> _requestSentRoute(Space space, String? note) => _route(
    RequestSentScreen(
      space: space,
      note: note,
      onJoinAnother: () => Navigator.of(context).pushReplacement(_joinRoute()),
    ),
  );

  Future<List<JoinRequest>> _requestsFor(Space space) {
    // Only owners and admins verify requests.
    if (space.role != SpaceRole.owner && space.role != SpaceRole.admin) {
      return Future.value([]);
    }
    return _requests[space.id] ??= context
        .read<SpacesRepository>()
        .getJoinRequests(space.id)
        // The badge is a hint; don't fail the header over it.
        .catchError((_) => <JoinRequest>[]);
  }

  String? get _currentUserId => currentUserIdOf(context);

  Future<List<Channel>> _channelsFor(Space space) => _channels[space.id] ??=
      context.read<SpacesRepository>().getChannels(space.id);

  Future<void> _createChannel(Space space) async {
    final channel = await Navigator.of(context).push(
      _route<Channel>(
        NewChannelScreen(space: space, currentUserId: _currentUserId),
        dialog: true,
      ),
    );
    if (channel == null || !mounted) return;

    setState(() {
      _channels[space.id] = _channelsFor(
        space,
      ).then((channels) => [...channels, channel]);
    });
  }

  Future<void> _openChannel(Space space, Channel channel) async {
    await Navigator.of(
      context,
    ).push(_route<void>(ChatScreen.channel(space: space, channel: channel)));
    if (!mounted) return;
    // Opening it marked it read; reload so the unread badge clears.
    setState(() {
      _channels.remove(space.id);
    });
  }

  void _openDirectMessage(Space space, DirectMessage conversation) {
    // Read state comes back through the shared conversations list.
    Navigator.of(context).push(
      _route<void>(
        ChatScreen.directMessage(space: space, conversation: conversation),
      ),
    );
  }

  void _newDirectMessage(Space space) {
    Navigator.of(context).push(
      _route<void>(
        NewMessageScreen(spaces: [space], currentUserId: _currentUserId),
        dialog: true,
      ),
    );
  }

  Future<void> _openMembers(Space space) async {
    await Navigator.of(context).push(
      _route<void>(MembersScreen(space: space, currentUserId: _currentUserId)),
    );
    // Refresh the badge in case requests were verified or declined.
    if (!mounted) return;
    setState(() {
      _requests.remove(space.id);
    });
  }

  Widget _newButton(VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: context.palette.accent,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        // 44px tall touch target around the short label.
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      icon: const Icon(LucideIcons.plus, size: 18),
      label: const Text(AppConstants.newItem),
    );
  }

  Widget _message(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.palette.textMuted),
        ),
      ),
    );
  }

  /// Shown when there's no verified space to open: a new user, or one
  /// whose requests are all still pending.
  Widget _buildFallback(List<Space> allSpaces) {
    final palette = context.palette;
    final pending = allSpaces
        .where((s) => s.status == SpaceStatus.pending)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 20),
          child: Headline(AppConstants.spaces, size: 32),
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            children: [
              IconTile(
                icon: LucideIcons.house,
                size: 52,
                background: palette.primarySoft,
                foreground: palette.accent,
              ),
              const SizedBox(height: 16),
              Text(
                AppConstants.noSpaceYet,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppConstants.noSpaceYetBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: palette.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: CustomButton.primary(
                      icon: LucideIcons.link,
                      label: AppConstants.joinWithCode,
                      height: 48,
                      onPressed: _joinSpace,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      icon: LucideIcons.plus,
                      label: AppConstants.newSpace,
                      height: 48,
                      onPressed: _createSpace,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionLabel(AppConstants.waitingForApproval),
          for (final space in pending) ...[
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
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
                            AppConstants.waitingForAdmin,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RoleChip(role: space.role, status: space.status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _buildBody(Space space, List<Space> allSpaces) {
    return Column(
      children: [
        FutureBuilder<List<JoinRequest>>(
          future: _requestsFor(space),
          builder: (context, snapshot) => SpaceHeader(
            space: space,
            pendingMemberCount: snapshot.data?.length ?? 0,
            onSwitchSpace: () => _showSpaceSwitcher(allSpaces, space),
            onMembersTap: () => _openMembers(space),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            children: [
              FutureBuilder<List<Channel>>(
                future: _channelsFor(space),
                builder: (context, snapshot) => ProfileSection(
                  title: AppConstants.channels,
                  action: _newButton(() => _createChannel(space)),
                  children: [
                    if (snapshot.hasError)
                      _message(snapshot.error.toString())
                    else if (!snapshot.hasData)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      for (final channel in snapshot.data!)
                        ChannelTile(
                          channel: channel,
                          onTap: () => _openChannel(space, channel),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              BlocBuilder<DirectMessagesCubit, DirectMessagesState>(
                builder: (context, state) {
                  final dms =
                      state.conversations
                          ?.where((dm) => dm.spaceId == space.id)
                          .toList()
                        ?..sort(DirectMessage.byRecent);
                  return ProfileSection(
                    title: AppConstants.directMessages,
                    action: _newButton(() => _newDirectMessage(space)),
                    children: [
                      if (dms == null && state.error != null)
                        _message(state.error!)
                      else if (dms == null)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (dms.isEmpty)
                        EmptyConversations(
                          onStart: () => _newDirectMessage(space),
                        )
                      else
                        for (final dm in dms)
                          DirectMessageTile(
                            message: dm,
                            onTap: () => _openDirectMessage(space, dm),
                          ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<Space>>(
          future: _spaces,
          builder: (context, snapshot) {
            // Keep showing the old list while a new future resolves.
            if (!snapshot.hasData && !snapshot.hasError) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _message(snapshot.error.toString());
            }

            final allSpaces = snapshot.data ?? <Space>[];
            final openable = _openable(allSpaces);
            if (openable.isEmpty) return _buildFallback(allSpaces);

            final space = _selected ?? openable.first;
            return _buildBody(space, allSpaces);
          },
        ),
      ),
    );
  }
}
