import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';

/// Real backend implementation. Placeholder until the API exists.
///
/// TODO: call the spaces list endpoint and map errors to [SpacesException].
class DioSpacesRepository implements SpacesRepository {
  @override
  Future<List<Space>> getMySpaces() {
    throw const SpacesException('Spaces are not available yet');
  }
}
