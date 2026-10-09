import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/mock/fixtures/spaces.dart';
import 'package:palvo/mock/mock_config.dart';

/// The user has only asked to join spaces; none have verified them yet.
const pendingOnly = MockScenario(name: 'pending_only', spaces: _pending);

List<Space> _pending() =>
    mockSpaces().where((space) => space.status == SpaceStatus.pending).toList();
