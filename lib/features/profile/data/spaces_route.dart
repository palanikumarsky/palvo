import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';

/// A route for [screen] that can still read the [SpacesRepository] and, when
/// there is one, the [DirectMessagesCubit].
///
/// Both are provided in MainShell, below the app's navigator, so pushed
/// routes can't see them unless they're handed along like this.
MaterialPageRoute<T> spacesRoute<T>(
  BuildContext context,
  Widget screen, {
  bool fullscreenDialog = false,
}) {
  final repository = context.read<SpacesRepository>();
  DirectMessagesCubit? directMessages;
  try {
    directMessages = context.read<DirectMessagesCubit>();
  } on ProviderNotFoundException {
    // Screens opened outside the shell (e.g. in tests) work without it.
  }

  return MaterialPageRoute<T>(
    fullscreenDialog: fullscreenDialog,
    builder: (_) {
      final child = RepositoryProvider.value(value: repository, child: screen);
      return directMessages == null
          ? child
          : BlocProvider.value(value: directMessages, child: child);
    },
  );
}
