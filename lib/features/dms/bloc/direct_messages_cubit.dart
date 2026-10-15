import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';

class DirectMessagesState extends Equatable {
  /// Null until the first load finishes.
  final List<DirectMessage>? conversations;

  /// Set when the last load failed.
  final String? error;

  const DirectMessagesState({this.conversations, this.error});

  /// Conversations with unread messages, for the DMs tab badge.
  int get unreadConversations =>
      conversations?.where((dm) => dm.unreadCount > 0).length ?? 0;

  @override
  List<Object?> get props => [conversations, error];
}

/// The user's conversations, shared by Home, the DMs tab and the tab badge
/// so they stay in step. Reloads by itself when live updates say a
/// conversation changed.
class DirectMessagesCubit extends Cubit<DirectMessagesState> {
  /// One reload for a burst of live updates.
  static const reloadDelay = Duration(milliseconds: 500);

  final SpacesRepository _repository;
  late final List<StreamSubscription<Object?>> _live;
  Timer? _reloadTimer;

  DirectMessagesCubit(this._repository) : super(const DirectMessagesState()) {
    _live = [
      _repository.conversationActivity.listen(_onActivity),
      _repository.liveUpdatesResumed.listen((_) => _reloadSoon()),
    ];
  }

  void _onActivity(String conversationId) {
    final conversations = state.conversations;
    // Not loaded yet: the first load has it. Channel activity: not ours.
    // TODO: a DM someone else just started isn't listed yet, so it only
    // shows on the next reload.
    if (conversations == null ||
        !conversations.any((dm) => dm.id == conversationId)) {
      return;
    }
    _reloadSoon();
  }

  void _reloadSoon() {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(reloadDelay, load);
  }

  @override
  Future<void> close() async {
    _reloadTimer?.cancel();
    for (final sub in _live) {
      await sub.cancel();
    }
    return super.close();
  }

  Future<void> load() async {
    try {
      final conversations = await _repository.getDirectMessages();
      if (!isClosed) emit(DirectMessagesState(conversations: conversations));
    } catch (e) {
      // Keep showing what we had, if anything.
      if (!isClosed) {
        emit(
          DirectMessagesState(
            conversations: state.conversations,
            error: e.toString(),
          ),
        );
      }
    }
  }

  /// Finds or starts the conversation with [userId] in [spaceId].
  Future<DirectMessage> open(String spaceId, String userId) async {
    final dm = await _repository.openDirectMessage(spaceId, userId);
    await load();
    return dm;
  }
}
