import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';

/// A route for [screen] that can still read the [SpacesRepository].
///
/// The repository is provided in MainShell, below the app's navigator, so
/// pushed routes can't see it unless it's handed along like this.
MaterialPageRoute<T> spacesRoute<T>(
  BuildContext context,
  Widget screen, {
  bool fullscreenDialog = false,
}) {
  final repository = context.read<SpacesRepository>();
  return MaterialPageRoute<T>(
    fullscreenDialog: fullscreenDialog,
    builder: (_) => RepositoryProvider.value(value: repository, child: screen),
  );
}
