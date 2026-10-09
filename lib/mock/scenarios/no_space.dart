import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/mock/mock_config.dart';

/// A new user who hasn't joined any space yet.
const noSpace = MockScenario(name: 'no_space', spaces: _none);

List<Space> _none() => const [];
