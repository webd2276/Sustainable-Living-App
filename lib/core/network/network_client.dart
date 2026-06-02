import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/app_exception.dart';
import '../security/secure_storage_service.dart';

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final dioProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return NetworkClientFactory(secureStorage).create();
});

class NetworkClientFactory {
  NetworkClientFactory(this._secureStorage);

  final SecureStorageService _secureStorage;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://api.sustainable-living.local',
        ),
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read('auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (_shouldRetry(error)) {
            final response = await _retry(dio, error.requestOptions);
            return handler.resolve(response);
          }
          handler.reject(error);
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          requestHeader: false,
        ),
      );
    }

    return dio;
  }

  bool _shouldRetry(DioException error) {
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        error.response?.statusCode == 503;
  }

  Future<Response<dynamic>> _retry(Dio dio, RequestOptions requestOptions) {
    return dio.fetch<dynamic>(
      requestOptions.copyWith(
        extra: {...requestOptions.extra, 'retried': true},
      ),
    );
  }
}

AppException mapDioException(DioException error) {
  final statusCode = error.response?.statusCode ?? 0;
  return AppException(
    code: statusCode == 0 ? error.type.name : statusCode.toString(),
    message: switch (statusCode) {
      400 => 'Please check the request and try again.',
      401 => 'Your session has expired. Please sign in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'We could not find that resource.',
      429 => 'Too many requests. Please wait a moment.',
      >= 500 => 'The service is temporarily unavailable.',
      _ => 'Network request failed. Check your connection.',
    },
    cause: error,
  );
}
