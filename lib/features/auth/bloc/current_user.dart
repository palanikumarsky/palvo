import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';

/// The signed-in user's id, or null when signed out or when there's no
/// [AuthBloc] above [context] (e.g. a screen pumped on its own in a test).
String? currentUserIdOf(BuildContext context) {
  try {
    final state = context.read<AuthBloc>().state;
    return state is Authenticated ? state.user.id : null;
  } on ProviderNotFoundException {
    return null;
  }
}

/// The signed-in user's name, or null like [currentUserIdOf].
String? currentUserNameOf(BuildContext context) {
  try {
    final state = context.read<AuthBloc>().state;
    return state is Authenticated ? state.user.name : null;
  } on ProviderNotFoundException {
    return null;
  }
}
