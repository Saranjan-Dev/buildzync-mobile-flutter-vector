import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../storage/token_storage.dart';

/// Injects Bearer auth token, `X-Correlation-Id`, and optional `Idempotency-Key`.
final class AuthAndTracingInterceptor extends Interceptor {
  AuthAndTracingInterceptor(
    this._tokenStorage, {
    Uuid? uuid,
    this.onUnauthorized,
  }) : _uuid = uuid ?? const Uuid();

  final TokenStorage _tokenStorage;
  final Uuid _uuid;
  final Future<void> Function()? onUnauthorized;

  static const String idempotencyKeyExtra = 'idempotencyKey';
  static const String requireIdempotencyExtra = 'requireIdempotencyKey';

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
    if (err.response?.statusCode == 401 && onUnauthorized != null) {
      await onUnauthorized!();
    }
    handler.next(err);
  }
}
