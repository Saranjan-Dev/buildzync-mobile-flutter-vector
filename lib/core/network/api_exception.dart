import 'package:flutter/foundation.dart';

/// RFC 9457 `application/problem+json` error payload returned by the backend.
@immutable
final class ProblemDetails {
  const ProblemDetails({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.errorCode,
    this.traceId,
    this.errors = const {},
  });

  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  final String? errorCode;
  final String? traceId;
  final Map<String, List<String>> errors;

  factory ProblemDetails.fromJson(Map<String, dynamic> json) {
    final rawErrors = json['errors'];
    final parsedErrors = <String, List<String>>{};
    if (rawErrors is Map<String, dynamic>) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        if (value is List) {
          parsedErrors[entry.key] = value.map((e) => e.toString()).toList();
        } else if (value != null) {
          parsedErrors[entry.key] = [value.toString()];
        }
      }
    }

    final rawFieldErrors = json['fieldErrors'];
    if (rawFieldErrors is List) {
      for (final item in rawFieldErrors) {
        if (item is Map<String, dynamic>) {
          final field = (item['field'] as String?)?.trim() ?? 'general';
          final msg = (item['message'] as String?)?.trim() ??
              (item['code'] as String?)?.trim() ??
              'Invalid value.';
          parsedErrors.putIfAbsent(field, () => <String>[]).add(msg);
        }
      }
    }

    return ProblemDetails(
      type: json['type'] as String?,
      title: json['title'] as String?,
      status: (json['status'] as num?)?.toInt(),
      detail: json['detail'] as String?,
      errorCode: json['errorCode'] as String?,
      traceId: json['traceId'] as String?,
      errors: parsedErrors,
    );
  }

  /// Returns a concise user-facing error message, preferring specific field
  /// error details when the top-level `detail` is generic validation text.
  String? get firstFieldError {
    for (final list in errors.values) {
      if (list.isNotEmpty) return list.first;
    }
    return null;
  }
}

/// Typed exception hierarchy mapping HTTP / RFC 9457 failures for UI states.
@immutable
sealed class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.problem});

  final String message;
  final int? statusCode;
  final ProblemDetails? problem;

  String? get traceId => problem?.traceId;
  String? get errorCode => problem?.errorCode;

  @override
  String toString() =>
      '$runtimeType(status: $statusCode, code: $errorCode, message: $message)';
}

final class BadRequestException extends ApiException {
  const BadRequestException({
    required super.message,
    super.statusCode = 400,
    super.problem,
  });
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    required super.message,
    super.statusCode = 401,
    super.problem,
  });
}

final class ForbiddenException extends ApiException {
  const ForbiddenException({
    required super.message,
    super.statusCode = 403,
    super.problem,
  });
}

final class NotFoundException extends ApiException {
  const NotFoundException({
    required super.message,
    super.statusCode = 404,
    super.problem,
  });
}

/// Raised on HTTP 409 Conflict or 412 Precondition Failed (e.g. stale `rowVersion`
/// or idempotency body mismatch).
final class ConflictException extends ApiException {
  const ConflictException({
    required super.message,
    super.statusCode = 409,
    super.problem,
  });
}

final class ValidationException extends ApiException {
  const ValidationException({
    required super.message,
    super.statusCode = 422,
    super.problem,
  });
}

final class RateLimitException extends ApiException {
  const RateLimitException({
    required super.message,
    super.statusCode = 429,
    super.problem,
  });
}

final class ServerException extends ApiException {
  const ServerException({
    required super.message,
    super.statusCode = 500,
    super.problem,
  });
}

final class NetworkException extends ApiException {
  const NetworkException({
    required super.message,
    super.statusCode,
    super.problem,
  });
}
