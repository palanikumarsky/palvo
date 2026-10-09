import 'package:palvo/features/profile/models/space.dart';

/// Contract for the signed-in user's spaces. Screens depend only on this, so
/// the mock and real (dio) implementations can be swapped freely.
///
/// Implementations throw [SpacesException] for expected failures.
abstract class SpacesRepository {
  Future<List<Space>> getMySpaces();
}
