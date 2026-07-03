/// Custom exception for API-related errors.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  final String message;
  final int? statusCode;
  final Object? originalError;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}
