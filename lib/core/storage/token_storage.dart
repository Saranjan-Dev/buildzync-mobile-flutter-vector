/// Abstraction for OS-backed credential and session token persistence.
///
/// Per `flutter_rules.md` and the technology stack spec, refresh tokens and
/// session secrets must never be stored in plain SharedPreferences.
abstract interface class TokenStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> saveTokens({required String accessToken, String? refreshToken});
  Future<void> clearTokens();
}
