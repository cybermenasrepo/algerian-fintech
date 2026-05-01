import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../storage/secure_storage.dart';

class JwtInterceptor extends Interceptor {
  JwtInterceptor({
    required this.storage,
    required this.dio,
    required this.onSessionExpired,
  });

  final SecureStorage storage;
  final Dio dio;
  final void Function() onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.accessToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.contains('/auth/')) {
      try {
        final refreshToken = await storage.refreshToken;
        if (refreshToken == null) {
          onSessionExpired();
          return handler.next(err);
        }

        // Attempt token refresh
        final response = await dio.post(
          ApiEndpoints.refresh,
          data: {'refresh_token': refreshToken},
          options: Options(
            headers: {'Authorization': null}, // Skip JWT interceptor for refresh
          ),
        );

        final newAccess  = response.data['access_token'] as String;
        final newRefresh = response.data['refresh_token'] as String;

        await storage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );

        // Retry the original request with the new access token
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccess';
        final retryResponse = await dio.fetch(retryOptions);
        handler.resolve(retryResponse);
      } on DioException {
        // Refresh failed — clear session and kick user to login
        await storage.clearSession();
        onSessionExpired();
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }
}
