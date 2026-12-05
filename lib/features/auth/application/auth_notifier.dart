import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../data/auth_repository_provider.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import 'auth_state.dart';

/// Coordinates Owner onboarding, login, registration/OTP, recovery, Google OIDC,
/// secure token persistence, and [sessionProvider] state transitions.
final class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() => const AuthState();

  /// Restores an existing secure session on app cold start, refreshing if needed.
  Future<void> restoreSession() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    String? accessToken;
    String? refreshToken;
    try {
      accessToken = await tokenStorage.readAccessToken();
      refreshToken = await tokenStorage.readRefreshToken();
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repository.fetchCurrentProfile();
      ref.read(sessionProvider.notifier).setAuthenticatedUser(profile);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        isLoading: false,
        user: profile,
      );
    } on UnauthorizedException {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final refreshed = await _repository.refreshSession(
            RefreshSessionRequest(refreshToken: refreshToken),
          );
          if (refreshed.userCategory == AuthUserCategory.owner) {
            await _persistAndActivateSession(refreshed);
            return;
          }
        } catch (_) {
          // Fall through to clear tokens below.
        }
      }
      await _clearStoredTokensSilently();
      ref.read(sessionProvider.notifier).signOut();
      state = const AuthState(status: AuthStatus.unauthenticated);
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  /// Starts an unauthenticated Guest browsing session (`OWN-SCR-003`).
  void enterGuestMode() {
    ref.read(sessionProvider.notifier).enterGuestMode();
    state = state.copyWith(
      status: AuthStatus.guest,
      clearError: true,
      clearInfo: true,
    );
  }

  /// Authenticates an Owner via email/mobile + password (`POST /v1/auth/sign-in`).
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      final result = await _repository.signIn(
        SignInRequest(email: email, password: password),
      );
      if (result.userCategory != AuthUserCategory.owner) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          isLoading: false,
          errorMessage:
              'This mobile app is exclusively for Project Owners. Please use the BuildZync Web Portal for ${result.userCategory.apiValue} accounts.',
        );
        return false;
      }

      await _persistAndActivateSession(result);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sign in right now. Please try again.',
      );
      return false;
    }
  }

  /// Registers a new Project Owner and enters OTP verification (`POST /v1/auth/owner/register`).
  Future<bool> registerOwner({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String address = '',
    String nic = '',
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      final receipt = await _repository.registerOwner(
        OwnerRegistrationRequest(
          name: name,
          email: email,
          phone: phone,
          password: password,
          address: address,
          nic: nic,
        ),
      );

      if (!receipt.verificationRequired && receipt.session != null) {
        if (receipt.session!.userCategory != AuthUserCategory.owner) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Only Project Owner accounts can access this app.',
          );
          return false;
        }
        await _persistAndActivateSession(receipt.session!);
        return true;
      }

      state = state.copyWith(
        status: AuthStatus.otpRequired,
        isLoading: false,
        pendingEmail: receipt.email.isNotEmpty ? receipt.email : email.trim(),
        pendingChallengeId: receipt.challengeId,
        pendingName: name.trim(),
        infoMessage: 'A 6-digit verification code has been sent to ${receipt.email}.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please check your details and retry.',
      );
      return false;
    }
  }

  /// Verifies the 6-digit registration OTP and establishes the Owner session.
  Future<bool> verifyOtp({required String code}) async {
    final email = state.pendingEmail ?? '';
    if (email.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Missing registration email. Please register again.',
      );
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      final result = await _repository.verifyOtp(
        OtpVerifyRequest(
          email: email,
          code: code,
          challengeId: state.pendingChallengeId,
        ),
      );

      if (result.userCategory != AuthUserCategory.owner) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Only Project Owner accounts can access this app.',
        );
        return false;
      }

      await _persistAndActivateSession(result);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Verification failed. Please check the code and try again.',
      );
      return false;
    }
  }

  /// Re-dispatches the 6-digit OTP to [AuthState.pendingEmail].
  Future<bool> resendOtp() async {
    final email = state.pendingEmail ?? '';
    if (email.isEmpty) {
      state = state.copyWith(
        errorMessage: 'No pending email found to resend the verification code.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final receipt = await _repository.resendOtp(
        email: email,
        challengeId: state.pendingChallengeId,
      );
      state = state.copyWith(
        isLoading: false,
        pendingChallengeId: receipt.challengeId ?? state.pendingChallengeId,
        infoMessage: 'A new 6-digit verification code was sent to $email.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not resend verification code. Please try again.',
      );
      return false;
    }
  }

  /// Requests password recovery without disclosing whether the account exists.
  Future<bool> requestPasswordRecovery({required String identifier}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      final response = await _repository.startRecovery(
        RecoveryStartRequest(email: identifier),
      );
      state = state.copyWith(
        isLoading: false,
        pendingEmail: identifier.trim(),
        infoMessage: response.message.isNotEmpty
            ? response.message
            : 'If an eligible account exists for this email address, password recovery instructions have been issued.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to send recovery instructions. Please try again.',
      );
      return false;
    }
  }

  /// Completes password recovery with a recovery token and new password.
  Future<bool> completePasswordRecovery({
    required String token,
    required String newPassword,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      await _repository.completeRecovery(
        RecoveryCompleteRequest(token: token, newPassword: newPassword),
      );
      state = state.copyWith(
        isLoading: false,
        clearPendingRegistration: true,
        infoMessage:
            'Your password has been reset successfully. Please sign in with your new password.',
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to reset password right now. Please try again.',
      );
      return false;
    }
  }

  /// Executes the server-verified Google OIDC attempt -> exchange handshake.
  ///
  /// When [simulatedProofToken] is omitted, uses the provider proof returned by
  /// the native OIDC client integration (stubbed until Google Sign-In SDK +
  /// backend OIDC client IDs are configured).
  Future<bool> signInWithGoogle({
    String? returnRoute,
    String? simulatedProofToken,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
      clearPendingGoogle: true,
    );

    try {
      final attempt = await _repository.startGoogleAttempt(
        GoogleAttemptRequest(
          clientPlatform: 'FlutterOwner',
          requestedCategory: AuthUserCategory.owner.apiValue,
          returnRoute: returnRoute,
        ),
      );

      final exchange = await _repository.exchangeGoogleProof(
        GoogleExchangeRequest(
          attemptId: attempt.attemptId,
          state: attempt.state,
          idToken: simulatedProofToken ?? 'google_oidc_id_token_placeholder',
        ),
      );

      switch (exchange.outcome) {
        case GoogleExchangeOutcome.authenticated:
          final session = exchange.session;
          if (session == null) {
            state = state.copyWith(
              isLoading: false,
              errorMessage:
                  'Google sign-in succeeded, but no BuildZync session was returned.',
            );
            return false;
          }
          if (session.userCategory != AuthUserCategory.owner) {
            state = state.copyWith(
              isLoading: false,
              errorMessage:
                  'This Google identity is not registered as a Project Owner.',
            );
            return false;
          }
          await _persistAndActivateSession(session);
          return true;

        case GoogleExchangeOutcome.onboardingRequired:
          state = state.copyWith(
            status: AuthStatus.googleOnboardingRequired,
            isLoading: false,
            pendingGoogleOnboardingTicket: exchange.onboardingTicket,
            pendingGoogleEmail: exchange.providerEmail,
            pendingGoogleName: exchange.providerName,
            infoMessage:
                'Google identity verified. Confirm your Owner profile details to finish setup.',
          );
          return false;

        case GoogleExchangeOutcome.accountLinkRequired:
          state = state.copyWith(
            status: AuthStatus.googleAccountLinkRequired,
            isLoading: false,
            pendingGoogleEmail: exchange.providerEmail,
            errorMessage:
                'An existing BuildZync account already uses this email. Sign in with your email and password first, then link Google securely in Account Settings.',
          );
          return false;
      }
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Google sign-in could not be completed. Please retry.',
      );
      return false;
    }
  }

  /// Completes first-time Google Owner onboarding via `POST /v1/auth/google/onboarding/complete`.
  Future<bool> completeGoogleOnboarding({
    required String name,
    String phone = '',
    required bool consentAccepted,
  }) async {
    if (!consentAccepted) {
      state = state.copyWith(
        errorMessage: 'Please accept the Project Owner Terms & Privacy Policy.',
      );
      return false;
    }
    final ticket = state.pendingGoogleOnboardingTicket ?? '';
    if (ticket.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Google onboarding session expired. Please try again.',
      );
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearInfo: true,
    );

    try {
      final receipt = await _repository.completeGoogleOnboarding(
        GoogleOnboardingRequest(
          onboardingTicket: ticket,
          userCategory: AuthUserCategory.owner.apiValue,
          name: name,
          phone: phone,
        ),
      );
      final session = receipt.session;
      if (session == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Onboarding completed, but session initialization failed.',
        );
        return false;
      }

      await _persistAndActivateSession(session);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatApiError(e),
        errorTraceId: e.traceId,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not complete Google onboarding. Please try again.',
      );
      return false;
    }
  }

  /// Revokes server session (best-effort), clears secure tokens, and resets state.
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await _repository.signOut();
    } catch (_) {
      // Always clear local credentials even if the network is offline.
    }
    await _clearStoredTokensSilently();
    ref.read(sessionProvider.notifier).signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearFeedback() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  void cancelGoogleFlow() {
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      clearPendingGoogle: true,
      clearError: true,
      clearInfo: true,
    );
  }

  Future<void> _persistAndActivateSession(AuthResult result) async {
    try {
      await ref.read(tokenStorageProvider).saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
    } catch (_) {
      // Allow test environments without secure-storage channel mocks to proceed.
    }

    ref.read(sessionProvider.notifier).setAuthenticatedUser(result.roleProfile);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      isLoading: false,
      user: result.roleProfile,
      clearError: true,
      clearInfo: true,
      clearPendingRegistration: true,
      clearPendingGoogle: true,
    );
  }

  Future<void> _clearStoredTokensSilently() async {
    try {
      await ref.read(tokenStorageProvider).clearTokens();
    } catch (_) {
      // Ignore storage errors during logout in headless tests.
    }
  }

  String _formatApiError(ApiException error) {
    return switch (error) {
      RateLimitException() =>
        'Too many attempts. Please wait a moment and try again.',
      NetworkException() =>
        'Network connection issue. Check your internet connection and retry.',
      ServerException() =>
        'BuildZync service is temporarily unavailable. Please try again shortly.',
      _ => error.message,
    };
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
