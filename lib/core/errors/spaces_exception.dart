/// Thrown by a [SpacesRepository] when loading spaces fails for a reason that
/// is safe to show to the user.
class SpacesException implements Exception {
  final String message;
  const SpacesException(this.message);

  @override
  String toString() => message;
}
