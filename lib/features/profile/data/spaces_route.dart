import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/layout/readable_width.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';

/// A route for [screen] that can still read the [SpacesRepository] and, when
/// there are ones, the [DirectMessagesCubit] and [ThreadsCubit].
///
/// They're provided in MainShell, below the app's navigator, so pushed
/// routes can't see them unless they're handed along like this.
///
/// In the wide layout the screen is kept to a readable width unless
/// [fullWidth], which conversations use.
MaterialPageRoute<T> spacesRoute<T>(
  BuildContext context,
  Widget screen, {
  bool fullscreenDialog = false,
  bool fullWidth = false,
}) {
  final repository = context.read<SpacesRepository>();
  // Screens opened outside the shell (e.g. in tests) work without them.
  final directMessages = _readOrNull<DirectMessagesCubit>(context);
  final threads = _readOrNull<ThreadsCubit>(context);

  return MaterialPageRoute<T>(
    fullscreenDialog: fullscreenDialog,
    builder: (_) {
      Widget child = RepositoryProvider.value(
        value: repository,
        child: fullWidth ? screen : ReadableWidth(child: screen),
      );
      if (directMessages != null) {
        child = BlocProvider.value(value: directMessages, child: child);
      }
      if (threads != null) {
        child = BlocProvider.value(value: threads, child: child);
      }
      return child;
    },
  );
}

T? _readOrNull<T>(BuildContext context) {
  try {
    return context.read<T>();
  } on ProviderNotFoundException {
    return null;
  }
}
