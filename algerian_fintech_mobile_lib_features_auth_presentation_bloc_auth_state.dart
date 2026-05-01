import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override List<Object?> get props => [];
}

/// App launched, checking storage
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Async operation in progress
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// OTP sent successfully — show OTP entry screen
class AuthOtpSent extends AuthState {
  const AuthOtpSent({required this.phone});
  final String phone;
  @override List<Object?> get props => [phone];
}

/// Fully authenticated
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user, this.isNewUser = false});
  final UserEntity user;
  final bool isNewUser;
  @override List<Object?> get props => [user, isNewUser];
}

/// No session
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Something went wrong
class AuthError extends AuthState {
  const AuthError({
    required this.message,
    this.attemptsRemaining,
    this.retryAfterSeconds,
  });
  final String message;
  final int? attemptsRemaining;
  final int? retryAfterSeconds;
  @override List<Object?> get props => [message, attemptsRemaining, retryAfterSeconds];
}
