import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Send OTP SMS to [phone] via Twilio Verify.
  /// Returns [Right(unit)] on success, [Left(Failure)] on error.
  Future<Either<Failure, Unit>> sendOtp(String phone);

  /// Verify the OTP [code] for [phone].
  /// Returns [Right(UserEntity)] with tokens already persisted to SecureStorage.
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  });

  /// Refresh access token using stored refresh token.
  Future<Either<Failure, Unit>> refreshToken();

  /// Revoke refresh token and clear local session.
  Future<Either<Failure, Unit>> logout();

  /// Return the currently authenticated user from local cache / API.
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// True if a valid session exists in SecureStorage.
  Future<bool> get hasSession;
}
