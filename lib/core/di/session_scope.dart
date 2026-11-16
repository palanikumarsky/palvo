import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/di/session_dependencies.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';

/// Provides the [SessionDependencies] of the signed-in [user] to [child].
///
/// It sits above the app's navigator, so every route can read the
/// [SpacesRepository], [DirectMessagesCubit] and [ThreadsCubit].
///
/// On sign-out the session is ended but stays provided: the signed-in
/// screens are still on screen while the sign-in screen fades in over them.
/// It's disposed when the next session replaces it.
class SessionScope extends StatefulWidget {
  /// The signed-in user, or null when signed out.
  final User? user;
  final Widget child;

  const SessionScope({super.key, required this.user, required this.child});

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  /// Keeps [SessionScope.child] (the navigator and its routes) alive when
  /// the first session's providers are added above it.
  final _childKey = GlobalKey();

  late final AppDependencies _deps = context.read<AppDependencies>();
  SessionDependencies? _session;

  @override
  void initState() {
    super.initState();
    _userChanged();
  }

  @override
  void didUpdateWidget(SessionScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user?.id != widget.user?.id) _userChanged();
  }

  void _userChanged() {
    final user = widget.user;
    if (user == null) {
      _session?.end();
    } else {
      _session?.dispose();
      _session = _deps.startSession(user);
    }
  }

  @override
  void dispose() {
    _session?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    final session = _session;
    if (session == null) return child;
    return RepositoryProvider<SpacesRepository>.value(
      value: session.spaces,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DirectMessagesCubit>.value(
            value: session.directMessages,
          ),
          BlocProvider<ThreadsCubit>.value(value: session.threads),
        ],
        child: child,
      ),
    );
  }
}
