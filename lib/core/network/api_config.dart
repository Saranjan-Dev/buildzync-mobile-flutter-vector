import 'package:flutter/foundation.dart';

/// Runtime API configuration injected via `--dart-define` or platform defaults
/// pointing to the local `.NET 10` `BuildZync.Api` backend (`launchSettings.json`
/// HTTP port `5204`).
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5204/api/v1';
    }
    return 'http://localhost:5204/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
