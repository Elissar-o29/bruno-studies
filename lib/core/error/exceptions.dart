/// Exceptions are thrown by data sources and caught by repositories,
/// which convert them into [Failure]s. They never reach the UI.
class ServerException implements Exception {
  const ServerException([this.message = 'Server error']);

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class AuthException implements Exception {
  const AuthException({required this.code, this.message = 'Auth error'});

  /// Thrown when a user-scoped Firestore call runs with nobody signed in.
  static const String notSignedInCode = 'not-signed-in';

  final String code;
  final String message;

  @override
  String toString() => 'AuthException($code): $message';
}

class CacheException implements Exception {
  const CacheException([this.message = 'Cache error']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}
