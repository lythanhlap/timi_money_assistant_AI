import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  final storage = ref.watch(flutterSecureStorageProvider);
  return SecureStorageService(storage);
});

final dioProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // interceptor xac thuc
  dio.interceptors.add(AuthInterceptor(secureStorage));

  // logger: catch req/res
  dio.interceptors.add(
    PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    )
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        final response = error.response;
        final data = response?.data;

        if (data is Map<String, dynamic>) {
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              error: ApiException(
                message: (data['message'] ?? 'Có lỗi xảy ra').toString(),
                statusCode: response?.statusCode,
                errors: data['errors'],
              ),
              response: response,
              type: error.type,
            ),
          );
          return;
        }

        handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: ApiException(
              message: 'Không thể kết nối tới máy chủ',
              statusCode: response?.statusCode,
            ),
            response: response,
            type: error.type,
          ),
        );
      },
    ),
  );

  return dio;
});