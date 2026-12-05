import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/session_provider.dart';
import '../storage/secure_token_storage.dart';
import 'api_config.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

/// Base HTTP client wrapping [Dio] with RFC 9457 error normalization,
/// correlation tracing, optimistic concurrency (`If-Match`), and idempotency.
final class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  dynamic _normalizeBody(Response<dynamic> response) {
    if (response.statusCode == 204) return null;
    final data = response.data;
    if (data is String && data.trim().isEmpty) return null;
    return data;
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? idempotencyKey,
    int? expectedVersion,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _buildMutationOptions(
          idempotencyKey: idempotencyKey,
          expectedVersion: expectedVersion,
        ),
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> postMultipart<T>(
    String path, {
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? idempotencyKey,
    int? expectedVersion,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _buildMutationOptions(
          idempotencyKey: idempotencyKey,
          expectedVersion: expectedVersion,
        ),
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? idempotencyKey,
    int? expectedVersion,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _buildMutationOptions(
          idempotencyKey: idempotencyKey,
          expectedVersion: expectedVersion,
        ),
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? idempotencyKey,
    int? expectedVersion,
    CancelToken? cancelToken,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _buildMutationOptions(
          idempotencyKey: idempotencyKey,
          expectedVersion: expectedVersion,
        ),
      );
      return parser(_normalizeBody(response));
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Options _buildMutationOptions({
    String? idempotencyKey,
    int? expectedVersion,
  }) {
    final headers = <String, dynamic>{};
    if (expectedVersion != null) {
      headers['If-Match'] = '"$expectedVersion"';
    }
    final extra = <String, dynamic>{};
    if (idempotencyKey != null) {
      extra[AuthAndTracingInterceptor.idempotencyKeyExtra] = idempotencyKey;
    }
    return Options(
      headers: headers.isEmpty ? null : headers,
      extra: extra.isEmpty ? null : extra,
    );
  }

  ApiException _mapDioException(DioException exception) {
    final response = exception.response;
    if (response == null) {
      return NetworkException(
        message: exception.message ?? 'Network connection error.',
      );
    }

    final statusCode = response.statusCode;
    final rawData = response.data;
    ProblemDetails? problem;
    if (rawData is Map<String, dynamic>) {
      problem = ProblemDetails.fromJson(rawData);
    }

    final fieldError = problem?.firstFieldError;
    final rawDetail = problem?.detail;
    final message =
        (rawDetail == 'One or more request fields failed validation.' &&
                fieldError != null)
            ? fieldError
            : (rawDetail ??
                  fieldError ??
                  problem?.title ??
                  exception.message ??
                  'Request failed with status $statusCode.');

    return switch (statusCode) {
      400 => BadRequestException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      401 => UnauthorizedException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      403 => ForbiddenException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      404 => NotFoundException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      409 || 412 => ConflictException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      422 => ValidationException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      429 => RateLimitException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      _ when statusCode != null && statusCode >= 500 => ServerException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
      _ => NetworkException(
        message: message,
        statusCode: statusCode,
        problem: problem,
      ),
    };
  }
}

final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final baseOptions = BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
    sendTimeout: ApiConfig.sendTimeout,
    contentType: Headers.jsonContentType,
  );
  final dio = Dio(baseOptions);
  final refreshDio = Dio(baseOptions);
  dio.interceptors.add(
    AuthAndTracingInterceptor(
      tokenStorage,
      dio: dio,
      refreshDio: refreshDio,
      onUnauthorized: () async {
        ref.read(sessionProvider.notifier).signOut();
      },
    ),
  );
  return dio;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
