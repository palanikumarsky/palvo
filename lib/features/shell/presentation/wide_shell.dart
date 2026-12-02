import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/layout/readable_width.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/channel/presentation/chat_screen.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/dms_screen.dart';
import 'package:palvo/features/dms/presentation/new_message_screen.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/home/presentation/join_space_screen.dart';
import 'package:palvo/features/home/presentation/new_channel_screen.dart';
import 'package:palvo/features/home/presentation/new_space_screen.dart';
import 'package:palvo/features/home/presentation/request_sent_screen.dart';
import 'package:palvo/features/home/widgets/no_space_view.dart';
import 'package:palvo/features/members/presentation/invites_screen.dart';
import 'package:palvo/features/members/presentation/members_screen.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/features/shell/widgets/sidebar.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';
import 'package:palvo/features/threads/presentation/threads_screen.dart';

/// What the content pane shows.
enum _ViewKind {
  channel,
  directMessage,
  threads,
  directMessages,
  members,
  profile,
}

typedef _View = ({_ViewKind kind, String? id});

/// The wide (web/desktop) layout, like palvo-web: a dark sidebar with the
/// space switcher, channels, DMs and account menu, and a content pane.
///
/// The content pane has its own navigator, so screens pushed from it (a
/// thread, invites, new channel) open inside the pane and the sidebar stays.
class WideShell extends StatefulWidget {
  /// How many DMs the sidebar lists before "Show all".
  static const dmLimit = 8;

  const WideShell({super.key});

  @override
  State<WideShell> createState() => _WideShellState();
}

class _WideShellState extends State<WideShell> {
  final _content = GlobalKey<NavigatorState>();

  List<Space>? _spaces;
  Object? _spacesError;
  String? _spaceId;

  /// Channels per space id. Missing while loading.
  final Map<String, List<Channel>> _channels = {};
  final Map<String, Object> _channelErrors = {};

  /// Join requests waiting per space id, for the members badge.
  final Map<String, int> _pendingRequests = {};

  /// Null shows the space's first channel.
  _View? _view;

  late final List<StreamSubscription<Object?>> _live;
  Timer? _reloadChannelsTimer;

  SpacesRepository get _repository => context.read<SpacesRepository>();

  @override
  void initState() {
    super.initState();
    _loadSpaces();
    _live = [
      _repository.conversationActivity.listen((_) => _reloadChannelsSoon()),
      _repository.liveUpdatesResumed.listen((_) => _reloadChannelsSoon()),
      // A pending request was verified: the space can be opened now.
      _repository.memberVerified.listen((_) => _loadSpaces()),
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

  // ---- Data ----

  Future<void> _loadSpaces({String? select}) async {
    try {
      final spaces = await _repository.getMySpaces();
      if (!mounted) return;
      setState(() {
        _spaces = spaces;
        _spacesError = null;
        if (select != null) {
          _spaceId = select;
          _view = null;
        }
      });
      final space = _space;
      if (space != null) _loadSpaceData(space);
    } catch (e) {
      if (mounted) setState(() => _spacesError = e);
    }
  }

  /// Verified spaces, the ones that can be opened.
  List<Space> get _openable => [
    for (final space in _spaces ?? const <Space>[])
      if (space.status == SpaceStatus.verified) space,
  ];

  Space? get _space {
    final openable = _openable;
    return openable.where((s) => s.id == _spaceId).firstOrNull ??
        openable.firstOrNull;
  }

  bool _canManage(Space space) =>
      space.role == SpaceRole.owner || space.role == SpaceRole.admin;

  void _loadSpaceData(Space space) {
    if (!_channels.containsKey(space.id)) _loadChannels(space);
    if (!_pendingRequests.containsKey(space.id)) _loadRequests(space);
  }

  Future<void> _loadChannels(Space space) async {
    try {
      final channels = await _repository.getChannels(space.id);
      if (!mounted) return;
      setState(() {
        _channels[space.id] = channels;
        _channelErrors.remove(space.id);
      });
    } catch (e) {
      if (mounted) setState(() => _channelErrors[space.id] = e);
    }
  }

  Future<void> _loadRequests(Space space) async {
    if (!_canManage(space)) return;
    try {
      final requests = await _repository.getJoinRequests(space.id);
      if (mounted) setState(() => _pendingRequests[space.id] = requests.length);
    } catch (_) {
      // The badge is a hint; leave it out.
    }
  }

  /// One reload of the shown space's channels for a burst of updates.
  void _reloadChannelsSoon() {
    _reloadChannelsTimer?.cancel();
    _reloadChannelsTimer = Timer(const Duration(seconds: 1), () {
      final space = _space;
      if (mounted && space != null) _loadChannels(space);
    });
  }

  // ---- Navigation ----

  void _show(_View? view) {
    final space = _space;
    final leavingMembers = _view?.kind == _ViewKind.members;
    setState(() => _view = view);
    // Opening a conversation marks it read, and members may have been
    // verified; refresh the badges.
    _reloadChannelsSoon();
    if (leavingMembers && space != null) _loadRequests(space);
  }

  void _selectSpace(Space space) {
    if (space.id == _space?.id) return;
    setState(() {
      _spaceId = space.id;
      _view = null;
    });
    _loadSpaceData(space);
  }

  NavigatorState get _navigator => _content.currentState!;

  Future<T?> _push<T>(Widget screen, {bool dialog = false}) => _navigator.push(
    spacesRoute<T>(context, screen, fullscreenDialog: dialog),
  );

  Future<void> _createSpace() async {
    final created = await _push<Space>(const NewSpaceScreen(), dialog: true);
    if (created != null && mounted) await _loadSpaces(select: created.id);
  }

  void _joinSpace() => _navigator.push(_joinRoute());

  // Join and "request sent" replace each other, so Done or back always
  // returns to where the user was.
  Route<void> _joinRoute() => spacesRoute(
    context,
    JoinSpaceScreen(
      onRequested: (space, note) {
        // Pending spaces show in the switcher but can't be opened yet.
        _loadSpaces();
        _navigator.pushReplacement(_requestSentRoute(space, note));
      },
    ),
  );

  Route<void> _requestSentRoute(Space space, String? note) => spacesRoute(
    context,
    RequestSentScreen(
      space: space,
      note: note,
      onJoinAnother: () => _navigator.pushReplacement(_joinRoute()),
    ),
  );

  Future<void> _createChannel(Space space) async {
    final channel = await _push<Channel>(
      NewChannelScreen(space: space, currentUserId: currentUserIdOf(context)),
      dialog: true,
    );
    if (channel == null || !mounted) return;
    setState(() {
      _channels[space.id] = [...?_channels[space.id], channel];
    });
    _show((kind: _ViewKind.channel, id: channel.id));
  }

  void _newDirectMessage(Space space) {
    _push<void>(
      NewMessageScreen(
        spaces: [space],
        currentUserId: currentUserIdOf(context),
      ),
      dialog: true,
    );
  }

  void _invite(Space space) {
    _push<void>(InvitesScreen(space: space, startWithNewCode: true));
  }

  void _signOut() => context.read<AuthBloc>().add(const SignOutRequested());

  User? _user() {
    try {
      // Only the user matters here, so other auth state changes don't rebuild.
      return context.select<AuthBloc, User?>((bloc) {
        final state = bloc.state;
        return state is Authenticated ? state.user : null;
      });
    } on ProviderNotFoundException {
      return null;
    }
  }

  // ---- Content pane ----

  Widget _centeredMessage({
    required IconData icon,
    required String title,
    String? body,
    VoidCallback? onRetry,
  }) {
    final palette = context.palette;
    return ColoredBox(
      color: palette.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: palette.textMuted),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              if (body != null) ...[
                const SizedBox(height: 6),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: palette.textMuted),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onRetry,
                  child: const Text(AppConstants.tryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The page for [view], and a key that changes with it so switching
  /// views drops anything pushed on top of the old one.
  (String, Widget) _page(Space space, _View? view) {
    switch (view?.kind) {
      case _ViewKind.threads:
        return ('threads', const ReadableWidth(child: ThreadsScreen()));
      case _ViewKind.directMessages:
        return ('dms', const ReadableWidth(child: DmsScreen()));
      case _ViewKind.profile:
        return ('profile', const ReadableWidth(child: ProfileScreen()));
      case _ViewKind.members:
        return (
          'members/${space.id}',
          ReadableWidth(
            child: MembersScreen(
              space: space,
              currentUserId: currentUserIdOf(context),
            ),
          ),
        );
      case _ViewKind.directMessage:
        final dm = context
            .read<DirectMessagesCubit>()
            .state
            .conversations
            ?.where((d) => d.id == view!.id)
            .firstOrNull;
        if (dm == null) break;
        return (
          'dm/${dm.id}',
          ChatScreen.directMessage(
            key: ValueKey(dm.id),
            space: space,
            conversation: dm,
          ),
        );
      case _ViewKind.channel:
      case null:
        break;
    }

    // A channel: the chosen one, or the space's first like palvo-web.
    final error = _channelErrors[space.id];
    final channels = _channels[space.id];
    if (channels == null && error != null) {
      return (
        'channels-error/${space.id}',
        _centeredMessage(
          icon: LucideIcons.triangleAlert,
          title: error.toString(),
          onRetry: () => _loadChannels(space),
        ),
      );
    }
    if (channels == null) {
      return (
        'loading/${space.id}',
        const Center(child: CircularProgressIndicator()),
      );
    }
    final channel =
        channels.where((c) => c.id == view?.id).firstOrNull ??
        channels.firstOrNull;
    if (channel == null) {
      return (
        'no-channels/${space.id}',
        _centeredMessage(
          icon: LucideIcons.messagesSquare,
          title: AppConstants.noChannelsYet,
          body: AppConstants.noChannelsYetBody,
        ),
      );
    }
    return (
      'channel/${channel.id}',
      ChatScreen.channel(
        key: ValueKey(channel.id),
        space: space,
        channel: channel,
      ),
    );
  }

  Widget _contentNavigator(String pageKey, Widget page) {
    return ClipRect(
      child: Navigator(
        key: _content,
        pages: [MaterialPage<void>(key: ValueKey(pageKey), child: page)],
        // The single page is replaced, never popped.
        onDidRemovePage: (_) {},
      ),
    );
  }

  // ---- Sidebar ----

  Widget _sidebar(Space space, List<Space> spaces, String currentChannelId) {
    final palette = context.palette;
    final user = _user();
    final view = _view;
    final channels = _channels[space.id];
    final channelError = _channelErrors[space.id];

    return Container(
      width: 288,
      color: palette.sidebar,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SidebarSpaceSwitcher(
            current: space,
            spaces: spaces,
            onSelect: _selectSpace,
            onJoinWithCode: _joinSpace,
            onNewSpace: _createSpace,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SidebarSection(
                  title: AppConstants.channels,
                  actionTooltip: AppConstants.newChannel,
                  onAction: () => _createChannel(space),
                  children: [
                    BlocSelector<ThreadsCubit, ThreadsState, int>(
                      selector: (state) => state.unreadThreads,
                      builder: (context, unreadThreads) => SidebarItem(
                        leading: const Icon(LucideIcons.messageSquareText),
                        label: AppConstants.threads,
                        selected: view?.kind == _ViewKind.threads,
                        emphasized: unreadThreads > 0,
                        trailing: SidebarBadge(count: unreadThreads),
                        onTap: () => _show((kind: _ViewKind.threads, id: null)),
                      ),
                    ),
                    if (channels == null)
                      _sidebarNote(
                        channelError == null
                            ? '${AppConstants.channels}…'
                            : channelError.toString(),
                        onRetry: channelError == null
                            ? null
                            : () => _loadChannels(space),
                      )
                    else
                      for (final channel in channels)
                        _channelItem(
                          channel,
                          selected: channel.id == currentChannelId,
                        ),
                  ],
                ),
                const SizedBox(height: 20),
                BlocBuilder<DirectMessagesCubit, DirectMessagesState>(
                  builder: (context, state) =>
                      _directMessagesSection(space, state),
                ),
                if (_canManage(space)) ...[
                  const SizedBox(height: 20),
                  SidebarSection(
                    title: AppConstants.manage,
                    children: [
                      SidebarItem(
                        leading: const Icon(LucideIcons.users),
                        label: AppConstants.members,
                        selected: view?.kind == _ViewKind.members,
                        trailing: SidebarBadge(
                          count: _pendingRequests[space.id] ?? 0,
                          semanticsLabel:
                              '${_pendingRequests[space.id]} ${AppConstants.waitingForVerification}',
                        ),
                        onTap: () => _show((kind: _ViewKind.members, id: null)),
                      ),
                      SidebarItem(
                        leading: const Icon(LucideIcons.userPlus),
                        label: AppConstants.invitePeople,
                        onTap: () => _invite(space),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 12),
            SidebarUserMenu(
              user: user,
              profileSelected: view?.kind == _ViewKind.profile,
              onProfile: () => _show((kind: _ViewKind.profile, id: null)),
              onSignOut: _signOut,
            ),
          ],
        ],
      ),
    );
  }

  Widget _sidebarNote(String text, {VoidCallback? onRetry}) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: palette.sidebarMuted),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: palette.sidebarText),
              child: const Text(AppConstants.tryAgain),
            ),
        ],
      ),
    );
  }

  Widget _channelItem(Channel channel, {required bool selected}) {
    // The open channel is being read, whatever the last count said.
    final unread = selected ? 0 : channel.unreadCount;
    return SidebarItem(
      leading: Icon(
        channel.isPrivate
            ? LucideIcons.lock
            : channel.adminsOnlyPost
            ? LucideIcons.megaphone
            : LucideIcons.hash,
      ),
      label: channel.name,
      selected: selected,
      emphasized: unread > 0,
      trailing: SidebarBadge(count: unread),
      onTap: () => _show((kind: _ViewKind.channel, id: channel.id)),
    );
  }

  Widget _directMessagesSection(Space space, DirectMessagesState state) {
    final dms =
        state.conversations?.where((dm) => dm.spaceId == space.id).toList()
          ?..sort(DirectMessage.byRecent);
    final openId = _view?.kind == _ViewKind.directMessage ? _view!.id : null;
    void showAll() => _show((kind: _ViewKind.directMessages, id: null));

    return SidebarSection(
      title: AppConstants.directMessages,
      onTitleTap: showAll,
      actionTooltip: AppConstants.newMessage,
      onAction: () => _newDirectMessage(space),
      children: [
        if (dms == null)
          _sidebarNote(
            state.error ?? '${AppConstants.directMessages}…',
            onRetry: state.error == null
                ? null
                : context.read<DirectMessagesCubit>().load,
          )
        else if (dms.isEmpty)
          SidebarItem(
            leading: const Icon(LucideIcons.plus),
            label: AppConstants.startConversation,
            onTap: () => _newDirectMessage(space),
          )
        else ...[
          for (final dm in dms.take(WideShell.dmLimit))
            _directMessageItem(dm, selected: dm.id == openId),
          if (dms.length > WideShell.dmLimit)
            SidebarItem(
              leading: const Icon(LucideIcons.ellipsis),
              label: AppConstants.showAll,
              selected: _view?.kind == _ViewKind.directMessages,
              onTap: showAll,
            ),
        ],
      ],
    );
  }

  Widget _directMessageItem(DirectMessage dm, {required bool selected}) {
    final unread = selected ? 0 : dm.unreadCount;
    return SidebarItem(
      leading: CircleAvatar(
        radius: 12,
        backgroundColor: dm.color,
        child: Text(
          dm.initial,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      label: dm.name,
      selected: selected,
      emphasized: unread > 0,
      trailing: SidebarBadge(count: unread),
      onTap: () => _show((kind: _ViewKind.directMessage, id: dm.id)),
    );
  }

  // ---- Build ----

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final spaces = _spaces;

    if (spaces == null) {
      return Scaffold(
        backgroundColor: palette.background,
        body: _spacesError == null
            ? const Center(child: CircularProgressIndicator())
            : _centeredMessage(
                icon: LucideIcons.triangleAlert,
                title: _spacesError.toString(),
                onRetry: _loadSpaces,
              ),
      );
    }

    final space = _space;
    if (space == null) {
      // Nothing to open yet: join or create, full width with no sidebar.
      return Scaffold(
        backgroundColor: palette.background,
        body: _contentNavigator(
          'no-space',
          ReadableWidth(
            child: Scaffold(
              backgroundColor: palette.background,
              body: SafeArea(
                child: NoSpaceView(
                  spaces: spaces,
                  onJoin: _joinSpace,
                  onCreate: _createSpace,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final (pageKey, page) = _page(space, _view);
    // The channel the content pane is showing, for the sidebar highlight.
    final currentChannelId = pageKey.startsWith('channel/')
        ? pageKey.substring('channel/'.length)
        : '';

    return Scaffold(
      backgroundColor: palette.background,
      body: Row(
        children: [
          _sidebar(space, spaces, currentChannelId),
          Expanded(child: _contentNavigator('${space.id}/$pageKey', page)),
        ],
      ),
    );
  }
}
