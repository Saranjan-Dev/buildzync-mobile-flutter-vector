import 'package:flutter/foundation.dart';

import '../../../data/models/user_profile.dart';

/// Explicit authentication workflow states for `AuthWorkspaceScreen` & guards.
enum AuthStatus {
  initial,
  unauthenticated,
  guest,
  authenticated,
  otpRequired,
  googleOnboardingRequired,
  googleAccountLinkRequired,
}

/// Immutable Riverpod state managed by `AuthNotifier`.
@immutable
final class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.isLoading = false,
    this.errorMessage,
    this.errorTraceId,
    this.infoMessage,
    this.pendingEmail,
    this.pendingChallengeId,
    this.pendingName,
    this.pendingGoogleOnboardingTicket,
    this.pendingGoogleEmail,
    this.pendingGoogleName,
    this.user,
  });

  final AuthStatus status;
  final bool isLoading;
  final String? errorMessage;
  final String? errorTraceId;
  final String? infoMessage;

  final String? pendingEmail;
  final String? pendingChallengeId;
  final String? pendingName;

  final String? pendingGoogleOnboardingTicket;
  final String? pendingGoogleEmail;
  final String? pendingGoogleName;

  final UserProfile? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => status == AuthStatus.guest;

  AuthState copyWith({
    AuthStatus? status,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? errorTraceId,
    String? infoMessage,
    bool clearInfo = false,
    String? pendingEmail,
    bool clearPendingRegistration = false,
    String? pendingChallengeId,
    String? pendingName,
    String? pendingGoogleOnboardingTicket,
    bool clearPendingGoogle = false,
    String? pendingGoogleEmail,
    String? pendingGoogleName,
    UserProfile? user,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorTraceId: clearError ? null : (errorTraceId ?? this.errorTraceId),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      pendingEmail: clearPendingRegistration
          ? null
          : (pendingEmail ?? this.pendingEmail),
      pendingChallengeId: clearPendingRegistration
          ? null
          : (pendingChallengeId ?? this.pendingChallengeId),
      pendingName: clearPendingRegistration
          ? null
          : (pendingName ?? this.pendingName),
      pendingGoogleOnboardingTicket: clearPendingGoogle
          ? null
          : (pendingGoogleOnboardingTicket ??
                this.pendingGoogleOnboardingTicket),
      pendingGoogleEmail: clearPendingGoogle
          ? null
          : (pendingGoogleEmail ?? this.pendingGoogleEmail),
      pendingGoogleName: clearPendingGoogle
          ? null
          : (pendingGoogleName ?? this.pendingGoogleName),
      user: clearUser ? null : (user ?? this.user),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          isLoading == other.isLoading &&
          errorMessage == other.errorMessage &&
          errorTraceId == other.errorTraceId &&
          infoMessage == other.infoMessage &&
          pendingEmail == other.pendingEmail &&
          pendingChallengeId == other.pendingChallengeId &&
          pendingName == other.pendingName &&
          pendingGoogleOnboardingTicket ==
              other.pendingGoogleOnboardingTicket &&
          pendingGoogleEmail == other.pendingGoogleEmail &&
          pendingGoogleName == other.pendingGoogleName &&
          user == other.user;

  @override
  int get hashCode => Object.hash(
    status,
    isLoading,
    errorMessage,
    errorTraceId,
    infoMessage,
    pendingEmail,
    pendingChallengeId,
    pendingName,
    pendingGoogleOnboardingTicket,
    pendingGoogleEmail,
    pendingGoogleName,
    user,
  );
}
