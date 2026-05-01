import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remote,
    required this.storage,
  });

  final AuthRemoteDatasource remote;
  final SecureStorage storage;

  @override
  Future<Either<Failure, Unit>> sendOtp(String phone) async {
    try {
      await remote.sendOtp(phone);
      return right(unit);
    } on NetworkException catch (e) {
      return left(NetworkFailure(message: e.message));
    } on RateLimitException catch (e) {
      return left(RateLimitFailure(retryAfterSeconds: e.retryAfterSeconds));
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message, statusCode: e.statusCode));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final result = await remote.verifyOtp(phone: phone, code: code);

      // Persist tokens immediately
      await storage.saveTokens(
        accessToken: result.tokens.accessToken,
        refreshToken: result.tokens.refreshToken,
      );
      await storage.write(StorageKeys.userId, result.user.id);
      await storage.write(StorageKeys.userPhone, result.user.phone);

      return right(result.user.toEntity());
    } on OtpException catch (e) {
      return left(OtpFailure(
        message: e.message,
        attemptsRemaining: e.attemptsRemaining,
      ));
    } on NetworkException catch (e) {
      return left(NetworkFailure(message: e.message));
    } on RateLimitException catch (e) {
      return left(RateLimitFailure(retryAfterSeconds: e.retryAfterSeconds));
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message, statusCode: e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Unit>> refreshToken() async {
    try {
      final stored = await storage.refreshToken;
      if (stored == null) return left(const UnauthorizedFailure());

      final tokens = await remote.refreshToken(stored);
      await storage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return right(unit);
    } on UnauthorizedException {
      await storage.clearSession();
      return left(const UnauthorizedFailure());
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      final token = await storage.refreshToken;
      if (token != null) await remote.logout(token);
    } finally {
      await storage.clearSession();
    }
    return right(unit);
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final user = await remote.getMe();
      return right(user.toEntity());
    } on UnauthorizedException {
      return left(const UnauthorizedFailure());
    } on NetworkException catch (e) {
      return left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<bool> get hasSession => storage.hasSession;
}
