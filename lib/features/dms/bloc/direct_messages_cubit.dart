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
/// so they stay in step.
class DirectMessagesCubit extends Cubit<DirectMessagesState> {
  final SpacesRepository _repository;

  DirectMessagesCubit(this._repository) : super(const DirectMessagesState());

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
