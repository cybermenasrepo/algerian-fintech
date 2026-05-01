// ─── Exceptions (thrown in data layer) ───────────────────────────────────────

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException({required this.message, this.statusCode});
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({this.message = 'No internet connection'});
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException({this.message = 'Session expired. Please log in again.'});
}

class RateLimitException implements Exception {
  final String message;
  final int? retryAfterSeconds;
  const RateLimitException({
    this.message = 'Too many attempts. Please try again later.',
    this.retryAfterSeconds,
  });
}

class ValidationException implements Exception {
  final Map<String, List<String>> errors;
  const ValidationException({required this.errors});

  String get firstError =>
      errors.values.isNotEmpty ? errors.values.first.first : 'Validation error';
}

class OtpException implements Exception {
  final String message;
  final int? attemptsRemaining;
  const OtpException({required this.message, this.attemptsRemaining});
}

class InsufficientFundsException implements Exception {
  final String message;
  const InsufficientFundsException({
    this.message = 'Solde insuffisant pour effectuer cette opération.',
  });
}
