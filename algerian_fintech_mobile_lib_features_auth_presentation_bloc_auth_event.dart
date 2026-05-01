// ─── Events ───────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override List<Object?> get props => [];
}

/// Check SecureStorage on cold start
class AuthCheckSessionRequested extends AuthEvent {
  const AuthCheckSessionRequested();
}

/// User typed phone and pressed "Envoyer le code"
class AuthSendOtpRequested extends AuthEvent {
  const AuthSendOtpRequested(this.phone);
  final String phone;
  @override List<Object?> get props => [phone];
}

/// User entered 6-digit code
class AuthVerifyOtpRequested extends AuthEvent {
  const AuthVerifyOtpRequested({required this.phone, required this.code});
  final String phone;
  final String code;
  @override List<Object?> get props => [phone, code];
}

/// User pressed "Se déconnecter"
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
