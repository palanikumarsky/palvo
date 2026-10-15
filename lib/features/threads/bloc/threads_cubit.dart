import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/models/thread.dart';

class ThreadsState extends Equatable {
  /// Null until the first load finishes.
  final List<ThreadSummary>? threads;

  /// Set when the last load failed.
  final String? error;

  const ThreadsState({this.threads, this.error});

  /// Threads with unread replies, for the Threads tab badge.
  int get unreadThreads =>
      threads?.where((t) => t.unreadReplies > 0).length ?? 0;

  @override
  List<Object?> get props => [threads, error];
}

/// The threads the user follows, shared by the Threads tab and its badge.
/// Reloads by itself when live updates say a reply changed.
class ThreadsCubit extends Cubit<ThreadsState> {
  /// One reload for a burst of live updates.
  static const reloadDelay = Duration(milliseconds: 500);

  final SpacesRepository _repository;
  late final List<StreamSubscription<Object?>> _live;
  Timer? _reloadTimer;

  ThreadsCubit(this._repository) : super(const ThreadsState()) {
    _live = [
      _repository.threadActivity.listen((_) => _reloadSoon()),
      _repository.liveUpdatesResumed.listen((_) => _reloadSoon()),
    ];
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
      final threads = await _repository.getThreads();
      if (!isClosed) emit(ThreadsState(threads: threads));
    } catch (e) {
      // Keep showing what we had, if anything.
      if (!isClosed) {
        emit(ThreadsState(threads: state.threads, error: e.toString()));
      }
    }
  }
}
