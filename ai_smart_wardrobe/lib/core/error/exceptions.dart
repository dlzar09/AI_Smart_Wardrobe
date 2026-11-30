/// Thrown by remote data sources; converted to a [ServerFailure] in repositories.
class ServerException implements Exception {
  const ServerException([this.message = 'Something went wrong. Try again.']);

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

/// Thrown when the device has no connection.
class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection.']);

  final String message;
}

/// Thrown by local data sources; converted to a [CacheFailure] in repositories.
class CacheException implements Exception {
  const CacheException([this.message = 'Could not read saved data.']);

  final String message;
}
