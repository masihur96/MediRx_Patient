import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/apis.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/storage_service.dart';

/// Centralized Dio HTTP client for MediRx Patient
class DataProvider {
  final Dio _dio;
  bool _isRefreshing = false;
  Completer<bool>? _refreshCompleter;

  Dio get dio => _dio;

  DataProvider()
      : _dio = Dio(
          BaseOptions(
            baseUrl: APIPath.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach Bearer token if available
          final token = await StorageService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          log('--> ${options.method} ${options.uri}');
          if (kDebugMode && options.method.toUpperCase() == 'POST') {
            debugPrint('--> POST ${options.uri}');
            debugPrint('Headers: ${options.headers}');
            debugPrint('Body: ${_formatLogData(options.data)}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          log('<-- ${response.statusCode} ${response.requestOptions.uri}');
          if (kDebugMode &&
              response.requestOptions.method.toUpperCase() == 'POST') {
            debugPrint(
                '<-- ${response.statusCode} POST ${response.requestOptions.uri}');
            debugPrint('Response: ${_formatLogData(response.data)}');
          }
          handler.next(response);
        },
        onError: (DioException error, handler) async {
          log('ERROR [${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
          if (kDebugMode &&
              error.requestOptions.method.toUpperCase() == 'POST') {
            debugPrint(
                'ERROR [${error.response?.statusCode}] POST ${error.requestOptions.uri}');
            debugPrint(
                'Error Response: ${_formatLogData(error.response?.data ?? error.message)}');
          }

          // Check for 401 Unauthorized for token refresh (skip for login / refresh-token endpoints)
          if (error.response?.statusCode == 401 &&
              !error.requestOptions.path.contains('/auth/login') &&
              !error.requestOptions.path.contains('/refresh-token')) {
            final refreshed = await _handleTokenRefresh();
            if (refreshed) {
              final token = await StorageService.getToken();
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await _dio.fetch(error.requestOptions);
                return handler.resolve(response);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }

          handler.next(error);
        },
      ),
    );
  }

  String _formatLogData(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      return 'FormData(fields: ${data.fields}, files: ${data.files.map((e) => e.key).toList()})';
    }
    try {
      return jsonEncode(data);
    } catch (_) {
      return data.toString();
    }
  }

  Future<bool> _handleTokenRefresh() async {
    if (_isRefreshing) {
      return await (_refreshCompleter?.future ?? Future.value(false));
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<bool>();

    try {
      final token = await StorageService.getToken() ??
          await StorageService.getRefreshToken();
      if (token == null || token.isEmpty) {
        _isRefreshing = false;
        _refreshCompleter?.complete(false);
        return false;
      }

      final refreshDio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final response = await refreshDio.post(
        APIPath.refreshToken,
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        final data = response.data;
        String? newToken;
        if (data is Map) {
          if (data['data'] is Map) {
            final inner = data['data'] as Map;
            newToken = inner['accessToken']?.toString() ??
                inner['access_token']?.toString() ??
                inner['token']?.toString() ??
                (inner['tokens'] is Map
                    ? (inner['tokens']['accessToken'] ??
                            inner['tokens']['token'])
                        ?.toString()
                    : null);
          }
          newToken ??= data['accessToken']?.toString() ??
              data['access_token']?.toString() ??
              data['token']?.toString() ??
              (data['tokens'] is Map
                  ? (data['tokens']['accessToken'] ?? data['tokens']['token'])
                      ?.toString()
                  : null);
        }

        if (newToken != null && newToken.isNotEmpty) {
          await StorageService.saveToken(newToken);
          _isRefreshing = false;
          _refreshCompleter?.complete(true);
          return true;
        }
      }
    } catch (e) {
      log('Token refresh error: $e');
    }

    _isRefreshing = false;
    _refreshCompleter?.complete(false);
    return false;
  }

  // ================= Generic Request Helpers =================

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException();
      case DioExceptionType.connectionError:
        return NetworkException();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String message = 'Server error occurred.';
        if (data is Map) {
          if (data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
            final errorsMap = data['errors'] as Map;
            final List<String> fieldErrors = [];
            errorsMap.forEach((_, value) {
              if (value is List && value.isNotEmpty) {
                fieldErrors.add(value.join(' '));
              } else if (value != null) {
                fieldErrors.add(value.toString());
              }
            });
            if (fieldErrors.isNotEmpty) {
              message = fieldErrors.join('\n');
            } else if (data['message'] != null) {
              message = data['message'].toString();
            }
          } else if (data['errors'] is List &&
              (data['errors'] as List).isNotEmpty) {
            final errorList = (data['errors'] as List)
                .where((e) => e != null && e.toString().trim().isNotEmpty)
                .map((e) => e.toString().trim())
                .toList();
            if (errorList.isNotEmpty) {
              message = errorList.join('\n');
            } else if (data['message'] != null) {
              message = data['message'].toString();
            }
          } else if (data['message'] != null) {
            message = data['message'].toString();
          }
        } else if (error.message != null) {
          message = error.message!;
        }
        if (statusCode == 401) {
          return UnauthorizedException(message: message, statusCode: statusCode);
        }
        return ServerException(message: message, statusCode: statusCode);
      default:
        return AppException(
          message: error.message ?? 'An unexpected error occurred.',
        );
    }
  }
}
