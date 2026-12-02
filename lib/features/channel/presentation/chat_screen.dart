import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/channel/widgets/message_composer.dart';
import 'package:palvo/features/channel/widgets/message_dividers.dart';
import 'package:palvo/features/channel/widgets/message_tile.dart';
import 'package:palvo/features/channel/widgets/read_only_note.dart';
import 'package:palvo/features/channel/widgets/typing_indicator.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/threads/presentation/thread_screen.dart';

/// A conversation, channel or DM: history (paged as you scroll up), unread
/// marker, typing indicator and composer.
class ChatScreen extends StatefulWidget {
  final Space space;
  final String conversationId;
  final String title;

  /// Shown before [title]: a lock for private channels, an avatar for DMs.
  final Widget? titleLeading;
  final String subtitle;
  final String composerHint;

  /// When false, [readOnlyNote] replaces the composer.
  final bool canPost;
  final String? readOnlyNote;

  /// Shown above the oldest message, or alone when there are none.
  final String startOfHistory;
  final bool isDirectMessage;

  const ChatScreen({
    super.key,
    required this.space,
    required this.conversationId,
    required this.title,
    this.titleLeading,
    required this.subtitle,
    required this.composerHint,
    this.canPost = true,
    this.readOnlyNote,
    required this.startOfHistory,
    this.isDirectMessage = false,
  });

  factory ChatScreen.channel({
    Key? key,
    required Space space,
    required Channel channel,
  }) {
    final canManage =
        space.role == SpaceRole.owner || space.role == SpaceRole.admin;
    final kind = channel.isPrivate
        ? AppConstants.privateChannel
        : channel.adminsOnlyPost
        ? AppConstants.announcementChannel
        : AppConstants.publicChannel;
    return ChatScreen(
      key: key,
      space: space,
      conversationId: channel.id,
      title: channel.isPrivate ? channel.name : '# ${channel.name}',
      titleLeading: channel.isPrivate
          ? const Icon(LucideIcons.lock, size: 16)
          : null,
      subtitle: '${space.name} · $kind',
      composerHint: 'Message #${channel.name}',
      canPost: !channel.adminsOnlyPost || canManage,
      readOnlyNote: '${AppConstants.onlyAdminsCanPostIn} #${channel.name}.',
      startOfHistory: 'This is the start of #${channel.name}.',
    );
  }

  factory ChatScreen.directMessage({
    Key? key,
    required Space space,
    required DirectMessage conversation,
  }) {
    return ChatScreen(
      key: key,
      space: space,
      conversationId: conversation.id,
      title: conversation.name,
      titleLeading: CircleAvatar(
        radius: 14,
        backgroundColor: conversation.color,
        child: Text(
          conversation.initial,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      subtitle: '${space.name} · ${AppConstants.directMessage}',
      composerHint: 'Message ${conversation.name}',
      startOfHistory:
          'This is the start of your conversation with ${conversation.name}.',
      isDirectMessage: true,
    );
  }

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  /// Start loading older messages this close to the top.
  static const _loadOlderThreshold = 300.0;

  final _scrollController = ScrollController();
  final _composerController = TextEditingController();

  /// Oldest first.
  final List<ChannelMessage> _messages = [];
  DateTime? _lastReadAt;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingOlder = false;
  String? _error;
  List<String> _typing = const [];
  StreamSubscription<List<String>>? _typingSub;
  StreamSubscription<MessageChange>? _changesSub;
  StreamSubscription<void>? _resumedSub;

  /// Messages that arrived while the screen was open. They were seen as they
  /// came in, so the "New" line never goes above them.
  final Set<String> _arrivedLive = {};

  /// Marks the conversation read shortly after a burst of live messages.
  Timer? _markReadTimer;

  /// The composer text at the last change, so moving the cursor doesn't
  /// count as typing.
  String _composerText = '';

  /// Read once, so [dispose] can still reach it.
  late final SpacesRepository _repository = context.read<SpacesRepository>();
  String get _id => widget.conversationId;

  /// The signed-in user; their own messages are never "new" to them.
  String? _myId;

  /// DM previews and unread counts changed; refresh the shared list.
  void _refreshConversations() {
    if (!widget.isDirectMessage) return;
    try {
      context.read<DirectMessagesCubit>().load();
    } on ProviderNotFoundException {
      // Opened on its own (e.g. in a test); nothing to refresh.
    }
  }

  @override
  void initState() {
    super.initState();
    _myId = currentUserIdOf(context);
    _scrollController.addListener(_onScroll);
    final cached = _repository.cachedMessages(_id);
    if (cached == null) {
      _loadLatest();
    } else {
      // Show what was there last time, and fetch what changed since.
      _messages.addAll(cached.messages);
      _hasMore = cached.hasMore;
      _loading = false;
      _refresh();
    }
    _typingSub = _repository
        .typingIn(widget.space.id, _id)
        .listen((names) => setState(() => _typing = names));
    _changesSub = _repository
        .messageChangesIn(widget.space.id, _id)
        .listen(_onChange);
    _resumedSub = _repository.liveUpdatesResumed.listen((_) => _catchUp());
    _composerController.addListener(_onComposerChanged);
  }

  @override
  void dispose() {
    if (!_loading && _error == null) {
      _repository.cacheMessages(
        _id,
        MessagePage(
          messages: _messages.where((m) => !m.pending).toList(),
          hasMore: _hasMore,
        ),
      );
    }
    _typingSub?.cancel();
    _changesSub?.cancel();
    _resumedSub?.cancel();
    _markReadTimer?.cancel();
    _scrollController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  Future<void> _loadLatest() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _repository.getMessages(widget.space.id, _id);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(page.messages);
        _hasMore = page.hasMore;
        // Remember the old read position for the "New" line, then mark
        // everything read.
        _lastReadAt = page.lastReadAt;
        _loading = false;
      });
      unawaited(
        _repository
            .markRead(widget.space.id, _id)
            .then((_) => _refreshConversations())
            .catchError((_) {}),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _onComposerChanged() {
    final text = _composerController.text;
    if (text == _composerText) return;
    _composerText = text;
    if (text.trim().isNotEmpty) _repository.sendTyping(widget.space.id, _id);
  }

  int _indexOfId(String id) => _messages.indexWhere((m) => m.id == id);

  void _onChange(MessageChange change) {
    // _loadLatest replaces the whole list when it lands. (A change in that
    // short window is picked up by the next catch-up.)
    if (_loading) return;
    setState(() {
      switch (change) {
        case MessageAdded(:final message):
          final index = _indexOfId(message.id);
          if (index != -1) {
            _messages[index] = message;
            return;
          }
          // Our own send, echoed back before its REST response arrived.
          final pending = message.authorId == _myId
              ? _messages.indexWhere((m) => m.pending && m.text == message.text)
              : -1;
          if (pending != -1) {
            _messages[pending] = message;
          } else {
            _messages.add(message);
          }
          _arrivedLive.add(message.id);
        case MessageEdited(:final message):
          final index = _indexOfId(message.id);
          if (index != -1) _messages[index] = message;
        case ThreadChanged():
          final index = _indexOfId(change.messageId);
          if (index != -1) {
            _messages[index] = _messages[index].withThread(change);
          }
      }
    });
    if (change is MessageAdded && change.message.authorId != _myId) {
      _markReadSoon();
    }
  }

  void _markReadSoon() {
    _markReadTimer?.cancel();
    _markReadTimer = Timer(const Duration(seconds: 1), () {
      _repository
          .markRead(widget.space.id, _id)
          .then((_) => _refreshConversations())
          .catchError((_) {});
    });
  }

  /// Live updates were interrupted: load what we missed.
  Future<void> _catchUp() async {
    if (_loading || _error != null) return;
    final MessagePage page;
    try {
      page = await _repository.getMessages(widget.space.id, _id);
    } catch (_) {
      return; // Still offline; the next reconnect tries again.
    }
    if (!mounted) return;
    setState(() => _mergeLatest(page, seen: true));
    _markReadSoon();
  }

  /// Opened from the cache: fetch what changed since it was last open. The
  /// messages this brings weren't seen, so the "New" line can go above them.
  Future<void> _refresh() async {
    final MessagePage page;
    try {
      page = await _repository.getMessages(widget.space.id, _id);
    } catch (_) {
      return; // Keep showing the cache; the next reconnect tries again.
    }
    if (!mounted) return;
    setState(() {
      _lastReadAt = page.lastReadAt;
      _mergeLatest(page, seen: false);
    });
    unawaited(
      _repository
          .markRead(widget.space.id, _id)
          .then((_) => _refreshConversations())
          .catchError((_) {}),
    );
  }

  /// Merges the latest [page] into what's shown. If the newest message we
  /// have is still in it, keep the older pages we've loaded; otherwise start
  /// again from [page]. With [seen], its new messages never get the "New"
  /// line.
  void _mergeLatest(MessagePage page, {required bool seen}) {
    final known = _messages.where((m) => !m.pending).toList();
    final overlaps =
        known.isEmpty || page.messages.any((m) => m.id == known.last.id);
    if (!overlaps) {
      final pending = _messages.where((m) => m.pending).toList();
      _messages
        ..clear()
        ..addAll(page.messages)
        ..addAll(pending);
      _hasMore = page.hasMore;
      if (seen) _arrivedLive.addAll(page.messages.map((m) => m.id));
      return;
    }
    for (final message in page.messages) {
      final index = _indexOfId(message.id);
      if (index != -1) {
        _messages[index] = message;
      } else if (message.sentAt.isAfter(
        known.lastOrNull?.sentAt ?? DateTime(0),
      )) {
        // Newer than what we had: before any still-pending sends.
        final firstPending = _messages.indexWhere((m) => m.pending);
        _messages.insert(
          firstPending == -1 ? _messages.length : firstPending,
          message,
        );
        if (seen) _arrivedLive.add(message.id);
      }
    }
  }

  void _onScroll() {
    // The list is reversed, so the top of the history is maxScrollExtent.
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadOlderThreshold) {
      _loadOlder();
    }
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasMore || _messages.isEmpty) return;
    setState(() => _loadingOlder = true);
    try {
      final page = await _repository.getMessages(
        widget.space.id,
        _id,
        before: _messages.first.id,
      );
      if (!mounted) return;
      setState(() {
        _messages.insertAll(0, page.messages);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Leave hasMore as is; scrolling up again retries.
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _send() async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;

    // Show it straight away; swap in the server's copy when it lands.
    final pending = ChannelMessage(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      authorId: '',
      authorName: AppConstants.you,
      text: text,
      sentAt: DateTime.now(),
      pending: true,
    );
    setState(() => _messages.add(pending));
    _composerController.clear();
    if (_scrollController.hasClients) _scrollController.jumpTo(0);

    try {
      final sent = await _repository.sendMessage(widget.space.id, _id, text);
      if (!mounted) return;
      setState(() {
        final index = _messages.indexOf(pending);
        if (_indexOfId(sent.id) != -1) {
          // The live update got here first.
          _messages.remove(pending);
        } else if (index != -1) {
          _messages[index] = sent;
        }
      });
      _refreshConversations();
    } catch (e) {
      if (!mounted) return;
      // Put the text back so nothing is lost.
      setState(() => _messages.remove(pending));
      if (_composerController.text.isEmpty) _composerController.text = text;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  /// The thread docked beside the chat in the wide layout.
  ChannelMessage? _dockedThread;

  ThreadScreen _threadScreen(ChannelMessage message, {VoidCallback? onClose}) =>
      ThreadScreen(
        key: onClose == null ? null : ValueKey(message.id),
        spaceId: widget.space.id,
        conversationId: _id,
        parentId: message.id,
        conversationLabel: widget.title,
        parent: message,
        canPost: widget.canPost,
        readOnlyNote: widget.readOnlyNote,
        onClose: onClose,
      );

  void _closeDockedThread() {
    setState(() => _dockedThread = null);
    // Reply counts may have changed while it was open.
    unawaited(_catchUp());
  }

  Future<void> _openThread(ChannelMessage message) async {
    // Wide screens dock the thread beside the chat, like palvo-web.
    if (context.isWideLayout) {
      setState(() => _dockedThread = message);
      return;
    }
    await Navigator.of(
      context,
    ).push(spacesRoute<void>(context, _threadScreen(message), fullWidth: true));
    // Reply counts may have changed while the thread covered this screen.
    if (mounted) unawaited(_catchUp());
  }

  Future<void> _showMessageActions(ChannelMessage message) async {
    final reply = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.palette.surface,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: Icon(
            LucideIcons.messagesSquare,
            color: context.palette.accent,
          ),
          title: Text(
            AppConstants.replyInThread,
            style: TextStyle(color: context.palette.textPrimary),
          ),
          onTap: () => Navigator.of(context).pop(true),
        ),
      ),
    );
    if (reply == true && mounted) unawaited(_openThread(message));
  }

  /// Rows oldest first: day dividers, the "New" line, and messages.
  List<Widget> _rows() {
    final rows = <Widget>[];
    var shownNew = false;
    for (var i = 0; i < _messages.length; i++) {
      final message = _messages[i];
      final previous = i == 0 ? null : _messages[i - 1];
      // A divider above a message always starts a new header group.
      var divided = false;
      if (previous == null || !isSameDay(previous.sentAt, message.sentAt)) {
        rows.add(DayDivider(label: dayLabel(message.sentAt)));
        divided = true;
      }
      final lastRead = _lastReadAt;
      // The line goes above the first unread message from someone else.
      if (!shownNew &&
          !message.pending &&
          !_arrivedLive.contains(message.id) &&
          message.authorId != _myId &&
          lastRead != null &&
          message.sentAt.isAfter(lastRead)) {
        rows.add(const NewMessagesDivider());
        shownNew = true;
        divided = true;
      }
      rows.add(
        MessageTile(
          key: ValueKey(message.id),
          message: message,
          showHeader: divided || !message.continuesFrom(previous),
          onOpenThread: () => _openThread(message),
          onLongPress: message.pending || message.deleted
              ? null
              : () => _showMessageActions(message),
        ),
      );
    }
    return rows;
  }

  Widget _centered(Widget child) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );

  Widget _buildBody() {
    if (_loading) return _centered(const CircularProgressIndicator());
    if (_error != null) {
      return _centered(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.textMuted),
            ),
            TextButton(onPressed: _loadLatest, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_messages.isEmpty) {
      return _centered(
        Text(
          widget.startOfHistory,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: context.palette.textMuted),
        ),
      );
    }

    final rows = _rows();
    return ListView.builder(
      controller: _scrollController,
      // Newest at the bottom, and the list opens there.
      reverse: true,
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      itemCount: rows.length + 1,
      itemBuilder: (context, index) {
        if (index == rows.length) {
          // Very top of the list.
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_hasMore) ...[
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: context.palette.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    _hasMore
                        ? AppConstants.loadingOlder
                        : widget.startOfHistory,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.palette.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return rows[rows.length - 1 - index];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final thread = _dockedThread;
    final chat = _buildChat();
    if (!context.isWideLayout) return chat;
    // Always the same Row, so opening a thread keeps the chat's scroll.
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth * Breakpoints.threadRatio).clamp(
          Breakpoints.threadMinWidth,
          Breakpoints.threadMaxWidth,
        );
        return Row(
          children: [
            Expanded(child: chat),
            if (thread != null)
              Container(
                width: width,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: context.palette.border),
                  ),
                ),
                child: _threadScreen(thread, onClose: _closeDockedThread),
              ),
          ],
        );
      },
    );
  }

  Widget _buildChat() {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: ChatAppBar(
        title: widget.title,
        subtitle: widget.subtitle,
        titleLeading: widget.titleLeading,
        trailing: HeaderIconButton(
          icon: LucideIcons.info,
          tooltip: AppConstants.channelInfo,
          // TODO: open channel details.
          onPressed: () {},
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: _buildBody(),
            ),
          ),
          TypingIndicator(names: _typing),
          if (widget.canPost)
            MessageComposer(
              controller: _composerController,
              hint: widget.composerHint,
              onSend: _send,
            )
          else
            ReadOnlyNote(text: widget.readOnlyNote ?? ''),
        ],
      ),
    );
  }
}
