import '../../../core/network/api_client.dart';
import '../../../core/network/api_envelope.dart';
import '../../../data/models/user_profile.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

/// Live ASP.NET Core / .NET JWT + Google OIDC adapter for [AuthRepository].
///
/// Consumes canonical API v2.4 Module 01 endpoints via [ApiClient] (whose
/// `baseUrl` already includes `/v1`).
final class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthResult> signIn(SignInRequest request) {
    return _apiClient.post<AuthResult>(
      '/auth/login',
      data: request.toJson(),
      parser: (data) => AuthResult.fromJson(_asMap(data)),
    );
  }

  @override
  Future<RegistrationReceipt> registerOwner(OwnerRegistrationRequest request) {
    return _apiClient.post<RegistrationReceipt>(
      '/auth/owner/register',
      data: request.toJson(),
      parser: (data) => RegistrationReceipt.fromJson(
        _asMap(data),
        fallbackEmail: request.email,
      ),
    );
  }

  @override
  Future<AuthResult> verifyOtp(OtpVerifyRequest request) {
    return _apiClient.post<AuthResult>(
      '/auth/mfa/verify',
      data: request.toJson(),
      parser: (data) => AuthResult.fromJson(_asMap(data)),
    );
  }

  @override
  Future<RegistrationReceipt> resendOtp({
    required String email,
    String? challengeId,
  }) {
    return _apiClient.post<RegistrationReceipt>(
      '/auth/otp/resend',
      data: {
        'email': email.trim(),
        if (challengeId != null && challengeId.isNotEmpty)
          'challengeId': challengeId,
      },
      parser: (data) =>
          RegistrationReceipt.fromJson(_asMap(data), fallbackEmail: email),
    );
  }

  @override
  Future<RecoveryStartResponse> startRecovery(RecoveryStartRequest request) {
    return _apiClient.post<RecoveryStartResponse>(
      '/auth/recovery/start',
      data: request.toJson(),
      parser: (data) => RecoveryStartResponse.fromJson(_asMap(data)),
    );
  }

  @override
  Future<CommandReceipt> completeRecovery(RecoveryCompleteRequest request) {
    return _apiClient.post<CommandReceipt>(
      '/auth/recovery/complete',
      data: request.toJson(),
      parser: (data) => CommandReceipt.fromJson(_asMap(data)),
    );
  }

  @override
  Future<AuthResult> refreshSession(RefreshSessionRequest request) {
    return _apiClient.post<AuthResult>(
      '/auth/refresh',
      data: request.toJson(),
      parser: (data) => AuthResult.fromJson(_asMap(data)),
    );
  }

  @override
  Future<void> signOut() {
    return _apiClient.post<void>(
      '/auth/logout',
      data: const <String, dynamic>{},
      parser: (_) {},
    );
  }

  @override
  Future<UserProfile> fetchCurrentProfile() {
    return _apiClient.get<UserProfile>(
      '/auth/me',
      parser: (data) => UserProfile.fromJson(_asMap(data)),
    );
  }

  @override
  Future<GoogleAttemptReceipt> startGoogleAttempt(
    GoogleAttemptRequest request,
  ) {
    return _apiClient.post<GoogleAttemptReceipt>(
      '/auth/google/attempts',
      data: request.toJson(),
      parser: (data) => GoogleAttemptReceipt.fromJson(_asMap(data)),
    );
  }

  @override
  Future<GoogleExchangeResult> exchangeGoogleProof(
    GoogleExchangeRequest request,
  ) {
    return _apiClient.post<GoogleExchangeResult>(
      '/auth/google/exchange',
      data: request.toJson(),
      parser: (data) => GoogleExchangeResult.fromJson(_asMap(data)),
    );
  }

  @override
  Future<GoogleOnboardingReceipt> completeGoogleOnboarding(
    GoogleOnboardingRequest request,
  ) {
    return _apiClient.post<GoogleOnboardingReceipt>(
      '/auth/google/onboarding',
      data: request.toJson(),
      parser: (data) => GoogleOnboardingReceipt.fromJson(_asMap(data)),
    );
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    return const <String, dynamic>{};
  }
}
