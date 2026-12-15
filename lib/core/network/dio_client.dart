import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import 'token_storage.dart';

class DioClient {
  DioClient._();
  static final DioClient _instance = DioClient._();
  factory DioClient() => _instance;

  VoidCallback? onUnauthorized;
  late final Dio _dio = _buildDio();
  Dio get dio => _dio;

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          final status = e.response?.statusCode;
          final path = e.requestOptions.path;
          if (status == 401 &&
              !path.endsWith(ApiConstants.login) &&
              !path.endsWith(ApiConstants.register)) {
            await TokenStorage.clearAll();
            onUnauthorized?.call();
          }

          final mapped = mapError(e);
          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: mapped,
              message: mapped.message,
            ),
          );
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          requestBody: false,
          responseBody: false,
        ),
      );
    }

    return dio;
  }

  /// Extracts the mapped [AppException] from a [DioException] or unknown error.
  static AppException unwrapError(Object error) {
    if (error is AppException) return error;
    if (error is DioException) {
      if (error.error is AppException) {
        return error.error as AppException;
      }
      return mapError(error);
    }
    return UnknownException(error.toString());
  }

  /// Maps DioException -> typed AppException
  static AppException mapError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const NetworkException('Connection timed out. Check your network.');
      case DioExceptionType.connectionError:
        return const NetworkException('No internet connection or server unreachable.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final data = e.response?.data;
        final msg = data is Map ? (data['message'] as String? ?? 'Server error') : 'Server error';
        final rawErrors = data is Map ? data['errors'] : null;
        final errors = rawErrors is Map ? Map<String, dynamic>.from(rawErrors) : null;
        if (status >= 500) return ServerException(msg);
        return ClientException(msg, status, errors: errors);
      default:
        if (e.error is AppException) return e.error as AppException;
        return UnknownException(e.message ?? 'An unexpected error occurred.');
    }
  }
}

