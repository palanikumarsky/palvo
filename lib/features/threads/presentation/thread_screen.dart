import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/channel/widgets/message_composer.dart';
import 'package:palvo/features/channel/widgets/message_dividers.dart';
import 'package:palvo/features/channel/widgets/message_tile.dart';
import 'package:palvo/features/channel/widgets/read_only_note.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';

/// One thread: the message it hangs off, its replies and a reply composer.
/// Opening it marks it read; replying follows it.
class ThreadScreen extends StatefulWidget {
  final String spaceId;

  /// The channel or DM the thread is in.
  final String conversationId;
  final String parentId;

  /// Where the thread is, e.g. "#night-shift" or a DM's name.
  final String conversationLabel;

  /// Shown straight away while the thread loads, when the opener has it.
  final ChannelMessage? parent;

  /// When false, [readOnlyNote] replaces the composer.
  final bool canPost;
  final String? readOnlyNote;

  /// Set when docked beside the chat: the header shows a cross that calls
  /// this instead of going back.
  final VoidCallback? onClose;

  const ThreadScreen({
    super.key,
    required this.spaceId,
    required this.conversationId,
    required this.parentId,
    required this.conversationLabel,
    this.parent,
    this.canPost = true,
    this.readOnlyNote,
    this.onClose,
  });

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final _scrollController = ScrollController();
  final _composerController = TextEditingController();

  ChannelMessage? _parent;

  /// Oldest first.
  final List<ChannelMessage> _replies = [];
  bool _loading = true;
  String? _error;

  /// Null until known.
  bool? _following;

  StreamSubscription<MessageChange>? _changesSub;
  StreamSubscription<void>? _resumedSub;

  /// Marks the thread read shortly after a burst of live replies.
  Timer? _markReadTimer;

  /// Replies that were unread when the thread opened, or arrived from
  /// someone else while it's open. The newest of them is highlighted.
  final Set<String> _newIds = {};

  /// Unread replies according to the Threads tab, read before opening
  /// marks them read. Null once applied to the first load.
  int? _unreadOnOpen;

  /// Read once, so [dispose] can still reach it.
  late final SpacesRepository _repository = context.read<SpacesRepository>();

  String? _myId;

  @override
  void initState() {
    super.initState();
    _myId = currentUserIdOf(context);
    _parent = widget.parent;
    _unreadOnOpen = _unreadFromThreadsTab();
    _changesSub = _repository
        .threadChangesIn(widget.spaceId, widget.conversationId, widget.parentId)
        .listen(_onChange);
    _resumedSub = _repository.liveUpdatesResumed.listen((_) => _load());
    _load();
  }

  @override
  void dispose() {
    _changesSub?.cancel();
    _resumedSub?.cancel();
    _markReadTimer?.cancel();
    _scrollController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  /// The followed threads' unread counts changed; refresh the shared list.
  void _refreshThreads() {
    try {
      context.read<ThreadsCubit>().load();
    } on ProviderNotFoundException {
      // Opened on its own (e.g. in a test); nothing to refresh.
    }
  }

  int _unreadFromThreadsTab() {
    try {
      final threads = context.read<ThreadsCubit>().state.threads ?? const [];
      for (final thread in threads) {
        if (thread.parent.id == widget.parentId) return thread.unreadReplies;
      }
    } on ProviderNotFoundException {
      // Opened on its own (e.g. in a test).
    }
    return 0;
  }

  /// Marks the last [count] replies from others as new.
  void _markNewest(int count) {
    for (final reply in _replies.reversed) {
      if (count <= 0) break;
      if (reply.authorId == _myId || reply.pending) continue;
      _newIds.add(reply.id);
      count--;
    }
  }

  /// The newest reply to highlight, if any.
  String? get _highlightedId {
    for (final reply in _replies.reversed) {
      if (_newIds.contains(reply.id)) return reply.id;
    }
    return null;
  }

  Future<void> _load() async {
    if (_parent == null) setState(() => _loading = true);
    try {
      final page = await _repository.getThread(
        widget.spaceId,
        widget.conversationId,
        widget.parentId,
      );
      if (!mounted) return;
      setState(() {
        _parent = page.parent;
        _replies
          ..removeWhere((r) => !r.pending)
          ..insertAll(0, page.replies);
        _loading = false;
        _error = null;
        final unread = _unreadOnOpen;
        if (unread != null) {
          _markNewest(unread);
          _unreadOnOpen = null;
        }
      });
      unawaited(_markRead());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        // Keep showing what we had, if anything.
        if (_replies.isEmpty) _error = e.toString();
        _loading = false;
      });
    }
  }

  int get _latestSeq => _replies.fold(0, (a, r) => max(a, r.seq));

  /// Marks every loaded reply read, and learns whether the user follows the
  /// thread from the answer.
  Future<void> _markRead() async {
    try {
      final state = await _repository.markThreadRead(
        widget.spaceId,
        widget.parentId,
        _latestSeq,
      );
      if (!mounted) return;
      setState(() => _following = state.following);
      _refreshThreads();
    } catch (_) {
      // Stays unread; the next open tries again.
    }
  }

  void _markReadSoon() {
    _markReadTimer?.cancel();
    _markReadTimer = Timer(const Duration(seconds: 1), _markRead);
  }

  int _indexOfId(String id) => _replies.indexWhere((r) => r.id == id);

  void _onChange(MessageChange change) {
    if (_parent == null) return; // _load has it.
    setState(() {
      switch (change) {
        case MessageAdded(:final message):
          final index = _indexOfId(message.id);
          if (index != -1) {
            _replies[index] = message;
            return;
          }
          // Our own reply, echoed back before its REST response arrived.
          final pending = message.authorId == _myId
              ? _replies.indexWhere((r) => r.pending && r.text == message.text)
              : -1;
          if (pending != -1) {
            _replies[pending] = message;
          } else {
            final firstPending = _replies.indexWhere((r) => r.pending);
            _replies.insert(
              firstPending == -1 ? _replies.length : firstPending,
              message,
            );
            if (message.authorId != _myId) _newIds.add(message.id);
          }
        case MessageEdited(:final message):
          if (message.id == widget.parentId) {
            _parent = message;
          } else {
            final index = _indexOfId(message.id);
            if (index != -1) _replies[index] = message;
          }
        case ThreadChanged():
          _parent = _parent!.withThread(change);
      }
    });
    if (change is MessageAdded && change.message.authorId != _myId) {
      _markReadSoon();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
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
      parentId: widget.parentId,
      pending: true,
    );
    setState(() => _replies.add(pending));
    _composerController.clear();
    _scrollToEnd();

    try {
      final sent = await _repository.sendReply(
        widget.spaceId,
        widget.conversationId,
        widget.parentId,
        text,
      );
      if (!mounted) return;
      setState(() {
        final index = _replies.indexOf(pending);
        if (_indexOfId(sent.id) != -1) {
          // The live update got here first.
          _replies.remove(pending);
        } else if (index != -1) {
          _replies[index] = sent;
        }
        // Replying follows the thread.
        _following = true;
      });
      _refreshThreads();
    } catch (e) {
      if (!mounted) return;
      // Put the text back so nothing is lost.
      setState(() => _replies.remove(pending));
      if (_composerController.text.isEmpty) _composerController.text = text;
      _showError(e);
    }
  }

  Future<void> _toggleFollow() async {
    final follow = _following != true;
    setState(() => _following = follow);
    try {
      if (follow) {
        await _repository.followThread(
          widget.spaceId,
          widget.conversationId,
          widget.parentId,
        );
      } else {
        await _repository.unfollowThread(
          widget.spaceId,
          widget.conversationId,
          widget.parentId,
        );
      }
      _refreshThreads();
    } catch (e) {
      if (!mounted) return;
      setState(() => _following = !follow);
      _showError(e);
    }
  }

  void _showError(Object e) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.toString())));
  }

  /// The parent on a surface band, a reply-count header, then replies
  /// with day dividers.
  List<Widget> _rows(ChannelMessage parent) {
    final palette = context.palette;
    final count = _replies.where((r) => !r.pending && !r.deleted).length;
    final highlighted = _highlightedId;
    final rows = <Widget>[
      Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(bottom: BorderSide(color: palette.border)),
        ),
        child: MessageTile(
          key: ValueKey(parent.id),
          message: parent,
          showThread: false,
        ),
      ),
      if (_replies.isEmpty)
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _loading ? '' : AppConstants.noRepliesYet,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: palette.textMuted),
          ),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Row(
            children: [
              Text(
                '$count ${count == 1 ? AppConstants.reply : AppConstants.replies}'
                    .toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: palette.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Divider(thickness: 1, color: palette.divider)),
            ],
          ),
        ),
    ];
    for (var i = 0; i < _replies.length; i++) {
      final reply = _replies[i];
      final previous = i == 0 ? parent : _replies[i - 1];
      final newDay = !isSameDay(previous.sentAt, reply.sentAt);
      if (newDay) rows.add(DayDivider(label: dayLabel(reply.sentAt)));
      final isNew = reply.id == highlighted;
      rows.add(
        MessageTile(
          key: ValueKey(reply.id),
          message: reply,
          isNew: isNew,
          // The first reply sits under the replies rule, not the parent, and
          // the NEW tag lives in the header.
          showHeader:
              i == 0 || newDay || isNew || !reply.continuesFrom(previous),
        ),
      );
    }
    return rows;
  }

  Widget _centered(Widget child) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );

  Widget _buildBody() {
    final parent = _parent;
    if (parent == null) {
      if (_loading) return _centered(const CircularProgressIndicator());
      return _centered(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.textMuted),
            ),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    final rows = _rows(parent);
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: rows.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) => index == rows.length
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          : rows[index],
    );
  }

  @override
  Widget build(BuildContext context) {
    final following = _following;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: ChatAppBar(
        title: AppConstants.thread,
        subtitle: widget.conversationLabel,
        onBack: widget.onClose,
        close: widget.onClose != null,
        trailing: following == null
            ? null
            : _FollowPill(following: following, onTap: _toggleFollow),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: _buildBody(),
            ),
          ),
          if (widget.canPost)
            MessageComposer(
              controller: _composerController,
              hint: AppConstants.replyInThread,
              onSend: _send,
            )
          else
            ReadOnlyNote(text: widget.readOnlyNote ?? ''),
        ],
      ),
    );
  }
}

/// Follow toggle: mint with a bell while following, neutral otherwise.
class _FollowPill extends StatelessWidget {
  final bool following;
  final VoidCallback onTap;

  const _FollowPill({required this.following, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = following ? palette.success : palette.textSecondary;
    return Material(
      color: following ? palette.successSoft : palette.surfaceMuted,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                following ? LucideIcons.bell : LucideIcons.bellOff,
                size: 15,
                color: foreground,
              ),
              const SizedBox(width: 6),
              Text(
                following ? AppConstants.following : AppConstants.follow,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
