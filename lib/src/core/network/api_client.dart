import 'package:dio/dio.dart';

import '../config/todo_config.dart';
import '../helpers/logger.dart';
import 'api_exception.dart';
import 'api_response.dart';

/// Generic HTTP client built on Dio.
class ApiClient {
  ApiClient(this._config) {
    _runtimeAuthToken = _config.authToken;
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.baseUrl,
        connectTimeout: _config.connectTimeout,
        receiveTimeout: _config.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ..._config.headers,
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _resolveAuthToken();
          if (token != null && token.isNotEmpty) {
            options.headers[_config.authHeaderName] = _formatAuthHeader(token);
          } else if (_config.requireAuth) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.cancel,
                error: 'Authentication token is required',
                message: 'Authentication token is required',
              ),
            );
          }

          Logger.debug('REQUEST[${options.method}] => ${options.uri}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          Logger.debug(
            'RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          Logger.error('API Error', error);
          handler.next(error);
        },
      ),
    );
  }

  final TodoConfig _config;
  late final Dio _dio;
  String? _runtimeAuthToken;

  TodoConfig get config => _config;

  /// Updates the auth token at runtime (e.g. after login or refresh).
  ///
  /// Pass `null` to clear the token.
  void updateAuthToken(String? token) {
    _runtimeAuthToken = token;
    Logger.info(
      token == null || token.isEmpty
          ? 'Auth token cleared'
          : 'Auth token updated',
    );
  }

  String? _resolveAuthToken() {
    final provided = _config.authTokenProvider?.call();
    if (provided != null && provided.isNotEmpty) {
      return provided;
    }
    if (_runtimeAuthToken != null && _runtimeAuthToken!.isNotEmpty) {
      return _runtimeAuthToken;
    }
    return _config.authToken;
  }

  String _formatAuthHeader(String token) {
    final scheme = _config.authScheme.trim();
    if (scheme.isEmpty) return token;
    return '$scheme $token';
  }

  /// Performs a GET request.
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        endpoint,
        queryParameters: queryParameters,
      );
      return _handleResponse(response, parser);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a POST request.
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic body,
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await _dio.post<dynamic>(endpoint, data: body);
      return _handleResponse(response, parser);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a PUT request.
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic body,
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await _dio.put<dynamic>(endpoint, data: body);
      return _handleResponse(response, parser);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Performs a DELETE request.
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic body,
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(endpoint, data: body);
      return _handleResponse(response, parser);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  ApiResponse<T> _handleResponse<T>(
    Response<dynamic> response,
    T Function(dynamic data)? parser,
  ) {
    final statusCode = response.statusCode ?? 0;
    if (statusCode >= 200 && statusCode < 300) {
      final data = response.data;
      if (parser != null) {
        return ApiResponse.success(parser(data), statusCode: statusCode);
      }
      return ApiResponse.success(data as T, statusCode: statusCode);
    }
    return ApiResponse.failure(
      'Request failed with status $statusCode',
      statusCode: statusCode,
    );
  }

  ApiException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = error.response?.data?.toString() ??
        error.message ??
        'Unknown network error';
    return ApiException(
      message: message,
      statusCode: statusCode,
      originalError: error,
    );
  }
}
