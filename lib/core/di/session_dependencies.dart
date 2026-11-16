import 'package:palvo/core/realtime/realtime_connection.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';

/// What exists only while a user is signed in: made by
/// AppDependencies.startSession, provided by SessionScope, and disposed on
/// sign-out.
class SessionDependencies {
  final User user;
  final SpacesRepository spaces;

  /// Live updates. Null on mocks or without a configured API.
  final RealtimeConnection? realtime;

  /// Conversations, shared by Home, the DMs tab and the DMs badge.
  final DirectMessagesCubit directMessages;

  /// Followed threads, shared by the Threads tab and its badge.
  final ThreadsCubit threads;

  SessionDependencies({required this.user, required this.spaces, this.realtime})
    : directMessages = DirectMessagesCubit(spaces)..load(),
      threads = ThreadsCubit(spaces)..load();

  /// Stops live updates at sign-out. The rest stays usable for the screens
  /// still fading out, until [dispose].
  void end() => realtime?.close();

  Future<void> dispose() async {
    end();
    await Future.wait([directMessages.close(), threads.close()]);
  }
}
