import 'package:equatable/equatable.dart';

// ─── Failures (returned in domain layer via Either<Failure, T>) ───────────────

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({required super.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Pas de connexion internet.'});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Session expirée. Veuillez vous reconnecter.',
  });
}

class OtpFailure extends Failure {
  final int? attemptsRemaining;
  const OtpFailure({required super.message, this.attemptsRemaining});

  @override
  List<Object?> get props => [message, attemptsRemaining];
}

class RateLimitFailure extends Failure {
  final int? retryAfterSeconds;
  const RateLimitFailure({
    super.message = 'Trop de tentatives. Réessayez plus tard.',
    this.retryAfterSeconds,
  });
}

class InsufficientFundsFailure extends Failure {
  const InsufficientFundsFailure({
    super.message = 'Solde insuffisant pour cette opération.',
  });
}

class ValidationFailure extends Failure {
  final Map<String, List<String>> errors;
  const ValidationFailure({required super.message, required this.errors});

  @override
  List<Object?> get props => [message, errors];
}
