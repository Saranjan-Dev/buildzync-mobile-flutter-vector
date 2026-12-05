import 'dart:async';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../storage/token_storage.dart';

/// Injects Bearer auth token, `X-Correlation-Id`, and optional `Idempotency-Key`,
/// and transparently refreshes expired JWT access tokens on HTTP `401` once.
final class AuthAndTracingInterceptor extends Interceptor {
  AuthAndTracingInterceptor(
    this._tokenStorage, {
    required Dio dio,
    Dio? refreshDio,
    Uuid? uuid,
    this.onUnauthorized,
  }) : _dio = dio,
       _refreshDio =
           refreshDio ??
           Dio(
             BaseOptions(
               baseUrl: dio.options.baseUrl,
               connectTimeout: dio.options.connectTimeout,
               receiveTimeout: dio.options.receiveTimeout,
               sendTimeout: dio.options.sendTimeout,
               contentType: Headers.jsonContentType,
             ),
           ),
       _uuid = uuid ?? const Uuid();

  final TokenStorage _tokenStorage;
  final Dio _dio;
  final Dio _refreshDio;
  final Uuid _uuid;
  final Future<void> Function()? onUnauthorized;

  static const String idempotencyKeyExtra = 'idempotencyKey';
  static const String requireIdempotencyExtra = 'requireIdempotencyKey';
  static const String _retriedAfterRefreshExtra = '_retriedAfterRefresh';

  Future<String?>? _inFlightRefresh;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['Accept'] = 'application/json';
    options.headers.putIfAbsent('X-Correlation-Id', () => _uuid.v4());

    final explicitIdempotency = options.extra[idempotencyKeyExtra] as String?;
    final requireIdempotency =
        options.extra[requireIdempotencyExtra] as bool? ?? false;
    if (explicitIdempotency != null && explicitIdempotency.isNotEmpty) {
      options.headers['Idempotency-Key'] = explicitIdempotency;
    } else if (requireIdempotency) {
      options.headers['Idempotency-Key'] = _uuid.v4();
    }

    final token = await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retriedAfterRefreshExtra] == true;

    if (statusCode != 401 || alreadyRetried || _isAuthEndpoint(options.path)) {
      if (statusCode == 401 &&
          alreadyRetried &&
          onUnauthorized != null &&
          !_isAuthEndpoint(options.path)) {
        await _clearAndNotifyUnauthorized();
      }
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessTokenOnce();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      await _clearAndNotifyUnauthorized();
      handler.next(err);
      return;
    }

    try {
      options.headers['Authorization'] = 'Bearer $newAccessToken';
      options.extra[_retriedAfterRefreshExtra] = true;
      final retryResponse = await _dio.fetch<dynamic>(options);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _clearAndNotifyUnauthorized();
      }
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  bool _isAuthEndpoint(String path) {
    final normalized = path.toLowerCase();
    return normalized.contains('/auth/login') ||
        normalized.contains('/auth/owner/register') ||
        normalized.contains('/auth/refresh') ||
        normalized.contains('/auth/logout') ||
        normalized.contains('/auth/google/') ||
        normalized.contains('/auth/mfa/');
  }

  Future<String?> _refreshAccessTokenOnce() {
    final existing = _inFlightRefresh;
    if (existing != null) {
      return existing;
    }

    final future = _performRefresh();
    _inFlightRefresh = future;
    future.whenComplete(() {
      if (identical(_inFlightRefresh, future)) {
        _inFlightRefresh = null;
      }
    });
    return future;
  }

  Future<String?> _performRefresh() async {
    try {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return null;
      }

      final response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        data: <String, dynamic>{'refreshToken': refreshToken},
        options: Options(headers: {'Accept': 'application/json'}),
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return null;
      }

      final accessToken = data['accessToken'] as String?;
      final rotatedRefreshToken = data['refreshToken'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        return null;
      }

      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: (rotatedRefreshToken != null &&
                rotatedRefreshToken.isNotEmpty)
            ? rotatedRefreshToken
            : refreshToken,
      );
      return accessToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearAndNotifyUnauthorized() async {
    try {
      await _tokenStorage.clearTokens();
    } catch (_) {
      // Ignore storage errors in headless tests.
    }
    if (onUnauthorized != null) {
      await onUnauthorized!();
    }
  }
}
