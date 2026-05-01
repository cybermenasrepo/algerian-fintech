import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../errors/exceptions.dart';
import '../storage/secure_storage.dart';
import 'jwt_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio create({
    required SecureStorage storage,
    required void Function() onSessionExpired,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'fr',
        },
      ),
    );

    // Logging (dev only)
    assert(() {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (o) => print('[DIO] $o'),
        ),
      );
      return true;
    }());

    // JWT auto-refresh
    dio.interceptors.add(
      JwtInterceptor(
        storage: storage,
        dio: dio,
        onSessionExpired: onSessionExpired,
      ),
    );

    // Error transformer
    dio.interceptors.add(_ErrorInterceptor());

    return dio;
  }
}

/// Converts DioException → typed app exceptions
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: const NetworkException(),
          type: err.type,
        ),
      );
    }

    final statusCode = err.response?.statusCode;
    final data = err.response?.data;

    if (statusCode == 429) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: RateLimitException(
            retryAfterSeconds:
                int.tryParse(err.response?.headers.value('Retry-After') ?? ''),
          ),
          type: err.type,
        ),
      );
    }

    if (statusCode == 401) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: const UnauthorizedException(),
          type: err.type,
        ),
      );
    }

    final message = data?['message'] as String? ?? 'Une erreur est survenue';
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: ServerException(message: message, statusCode: statusCode),
        type: err.type,
      ),
    );
  }
}
