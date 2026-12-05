import '../../../data/models/user_profile.dart';
import 'auth_models.dart';

/// Swappable repository contract for Owner authentication and session lifecycle.
///
/// Aligned to `authentication_contract.md` (`BZ-CONTRACT-AUTH-001`) and API v2.4
/// Module 01 endpoints. Swap between [StubAuthRepository] and [ApiAuthRepository]
/// in `auth_repository_provider.dart` with a single line.
abstract interface class AuthRepository {
  Future<AuthResult> signIn(SignInRequest request);

  Future<RegistrationReceipt> registerOwner(OwnerRegistrationRequest request);

  Future<AuthResult> verifyOtp(OtpVerifyRequest request);

  Future<RegistrationReceipt> resendOtp({
    required String email,
    String? challengeId,
  });

  /// Initiates password recovery; returns `true` identically for known and unknown
  /// identifiers per non-enumeration security rule.
  Future<bool> startRecovery(RecoveryStartRequest request);

  Future<void> completeRecovery(RecoveryCompleteRequest request);

  Future<AuthResult> refreshSession(RefreshSessionRequest request);

  Future<void> signOut();

  Future<UserProfile> fetchCurrentProfile();

  Future<GoogleAttemptReceipt> startGoogleAttempt(GoogleAttemptRequest request);

  Future<GoogleExchangeResult> exchangeGoogleProof(
    GoogleExchangeRequest request,
  );

  Future<GoogleOnboardingReceipt> completeGoogleOnboarding(
    GoogleOnboardingRequest request,
  );
}
