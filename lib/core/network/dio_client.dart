import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_provider.dart';
import '../storage/token_storage.dart';
import 'api_config.dart';
import 'mock_api_interceptor.dart';
import 'response_entity.dart';

typedef UnauthorizedCallback = void Function(String message);

Dio createLskkDio({
  required String baseUrl,
  required TokenStorage tokenStorage,
  required UnauthorizedCallback onUnauthorized,
  bool useMockApi = kDebugMode,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  // 1. Menempelkan Bearer token sebelum request dikirim atau dicegat mock.
  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );

  // 2. Mock API dipasang di lapisan Dio untuk latihan tanpa backend.
  if (useMockApi) {
    dio.interceptors.add(MockApiInterceptor());
  }

  // 3. Normalisasi error (401 auto-logout & masking 500) untuk mock maupun API asli.
  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final isLoginRequest = error.requestOptions.path.endsWith(
          '/auth/login',
        );

        final Object? rawData = error.response?.data;
        final String userMessage;
        if (statusCode != null && statusCode >= 500) {
          userMessage = 'Terjadi gangguan pada server. Silakan coba lagi.';
        } else if (rawData is JsonMap) {
          final parsed = ResponseEntity<Object?>.fromJson(rawData, null);
          userMessage = parsed.displayMessage;
        } else {
          userMessage =
              error.message ?? 'Terjadi kesalahan jaringan. Silakan coba lagi.';
        }

        if (statusCode == 401 && !isLoginRequest) {
          final refreshed = await tokenStorage.tryRefreshToken();
          if (refreshed) {
            final retryResponse = await dio.fetch<JsonMap>(
              error.requestOptions,
            );
            return handler.resolve(retryResponse);
          }
          await tokenStorage.clearSession();
          onUnauthorized(userMessage);
        }

        final apiException = ApiException(
          statusCode: statusCode ?? 0,
          message: userMessage,
        );

        return handler.next(
          error.copyWith(error: apiException, message: apiException.message),
        );
      },
    ),
  );

  return dio;
}

ApiException toApiException(DioException error) {
  final embedded = error.error;
  if (embedded is ApiException) {
    return embedded;
  }
  return ApiException(
    statusCode: error.response?.statusCode ?? 0,
    message: error.message ?? 'Terjadi kesalahan jaringan. Silakan coba lagi.',
  );
}

final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  return createLskkDio(
    baseUrl: ApiConfig.baseUrl,
    tokenStorage: tokenStorage,
    onUnauthorized: (message) {
      ref.read(authProvider.notifier).handleSessionExpired(message);
    },
  );
});
