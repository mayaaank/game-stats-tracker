class DuplicateGameException implements Exception {
  final String message;
  DuplicateGameException(this.message);

  @override
  String toString() => message;
}

class GameNotFoundException implements Exception {
  final String message;
  GameNotFoundException(this.message);

  @override
  String toString() => message;
}