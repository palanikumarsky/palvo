import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/mock/scenarios/errors.dart';
import 'package:palvo/mock/scenarios/happy_path.dart';
import 'package:palvo/mock/scenarios/no_space.dart';
import 'package:palvo/mock/scenarios/pending_only.dart';

/// Which fixtures the mock repositories serve, and which calls fail.
class MockScenario {
  final String name;
  final List<Space> Function() spaces;

  /// When set, sign in / sign up throw an AuthException with this code.
  final String? signInError;
  final String? signUpError;

  /// When set, the matching call throws with this message instead of
  /// succeeding.
  final String? spacesError;
  final String? createSpaceError;
  final String? inviteError;
  final String? membersError;
  final String? createChannelError;
  final String? directMessagesError;
  final String? messagesError;
  final String? sendMessageError;

  const MockScenario({
    required this.name,
    required this.spaces,
    this.signInError,
    this.signUpError,
    this.spacesError,
    this.createSpaceError,
    this.inviteError,
    this.membersError,
    this.createChannelError,
    this.directMessagesError,
    this.messagesError,
    this.sendMessageError,
  });
}

/// Run with `--dart-define=USE_MOCKS=false` to use the real API, and pick a
/// scenario with `--dart-define=MOCK_SCENARIO=no_space`.
class MockConfig {
  static const bool enabled = bool.fromEnvironment(
    'USE_MOCKS',
    defaultValue: true,
  );

  /// Simulated network latency for every mock call.
  static const Duration delay = Duration(milliseconds: 300);

  static const List<MockScenario> scenarios = [
    happyPath,
    noSpace,
    pendingOnly,
    errors,
  ];

  static const String _scenarioName = String.fromEnvironment(
    'MOCK_SCENARIO',
    defaultValue: 'happy_path',
  );

  static final MockScenario scenario = scenarios.firstWhere(
    (s) => s.name == _scenarioName,
    orElse: () => happyPath,
  );
}
