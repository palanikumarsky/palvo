import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/mock/mock_config.dart';

/// In-memory [SpacesRepository] that serves the active [MockScenario].
class MockSpacesRepository implements SpacesRepository {
  final MockScenario scenario;
  final Duration delay;

  MockSpacesRepository({MockScenario? scenario, this.delay = MockConfig.delay})
    : scenario = scenario ?? MockConfig.scenario;

  @override
  Future<List<Space>> getMySpaces() async {
    await Future.delayed(delay);

    final error = scenario.spacesError;
    if (error != null) throw SpacesException(error);
    return scenario.spaces();
  }
}
