class MatchNotFoundException implements Exception {
  final String message;
  MatchNotFoundException(this.message);

  @override
  String toString() => message;
}

class DuplicateMatchException implements Exception {
  final String message;
  DuplicateMatchException(this.message);

  @override
  String toString() => message;
}
