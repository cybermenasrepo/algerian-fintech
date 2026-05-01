import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDatasource {
  Future<void> sendOtp(String phone);
  Future<({TokenModel tokens, UserModel user})> verifyOtp({
    required String phone,
    required String code,
  });
  Future<TokenModel> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<UserModel> getMe();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  const AuthRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> sendOtp(String phone) async {
    try {
      await _dio.post(
        ApiEndpoints.sendOtp,
        data: {'phone': phone},
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<({TokenModel tokens, UserModel user})> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'code': code},
      );
      final data = response.data as Map<String, dynamic>;
      return (
        tokens: TokenModel.fromJson(data),
        user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<TokenModel> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
      );
      return TokenModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post(
        ApiEndpoints.logout,
        data: {'refresh_token': refreshToken},
      );
    } on DioException catch (_) {
      // Swallow — local cleanup happens regardless
    }
  }

  @override
  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Never _handleDioError(DioException e) {
    if (e.error is NetworkException)       throw e.error as NetworkException;
    if (e.error is UnauthorizedException)  throw e.error as UnauthorizedException;
    if (e.error is RateLimitException)     throw e.error as RateLimitException;
    if (e.error is OtpException)           throw e.error as OtpException;
    if (e.error is ServerException)        throw e.error as ServerException;

    final status = e.response?.statusCode;
    final msg    = (e.response?.data as Map?)?['message'] as String? ?? 'Erreur serveur';

    if (status == 422) {
      final errors = (e.response?.data['errors'] as Map?)
          ?.map((k, v) => MapEntry(k as String, List<String>.from(v as List)));
      throw ValidationException(errors: errors ?? {'_': [msg]});
    }

    throw ServerException(message: msg, statusCode: status);
  }
}
