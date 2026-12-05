import 'package:flutter/foundation.dart';

import '../../../data/models/user_profile.dart';

/// Canonical backend actor categories from `authentication_contract.md`.
enum AuthUserCategory {
  owner('OWNER'),
  contractorPm('CONTRACTOR_PM'),
  siteSupervisor('SITE_SUPERVISOR'),
  platformAdmin('PLATFORM_ADMIN');

  const AuthUserCategory(this.apiValue);

  final String apiValue;

  static AuthUserCategory fromApi(String? raw) {
    final normalized = raw?.trim().toUpperCase();
    return switch (normalized) {
      'OWNER' || 'PROJECTOWNER' || 'PROJECT_OWNER' => AuthUserCategory.owner,
      'CONTRACTOR_PM' || 'CONTRACTORPM' || 'CONTRACTOR' =>
        AuthUserCategory.contractorPm,
      'SITE_SUPERVISOR' ||
      'SITESUPERVISOR' ||
      'SITE_ENGINEER' ||
      'SITEENGINEER' => AuthUserCategory.siteSupervisor,
      'PLATFORM_ADMIN' || 'PLATFORMADMIN' || 'ADMIN' =>
        AuthUserCategory.platformAdmin,
      _ => AuthUserCategory.owner,
    };
  }
}

/// Request DTO for `POST /v1/auth/sign-in`.
@immutable
final class SignInRequest {
  const SignInRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
  };
}

/// Request DTO for `POST /v1/auth/owner/register`.
@immutable
final class OwnerRegistrationRequest {
  const OwnerRegistrationRequest({
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
    this.address = '',
    this.nic = '',
  });

  final String name;
  final String email;
  final String phone;
  final String password;
  final String address;
  final String nic;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'email': email.trim(),
    'phone': phone.trim(),
    'password': password,
    'address': address.trim(),
    'nic': nic.trim(),
  };
}

/// Response DTO returned by `POST /api/v1/auth/owner/register`.
@immutable
final class RegistrationReceipt {
  const RegistrationReceipt({
    required this.userId,
    required this.verificationRequired,
    required this.email,
    this.challengeId,
    this.session,
  });

  final String userId;
  final bool verificationRequired;
  final String email;
  final String? challengeId;
  final AuthResult? session;

  factory RegistrationReceipt.fromJson(
    Map<String, dynamic> json, {
    String fallbackEmail = '',
  }) {
    final accessToken = json['accessToken'] as String?;
    final userMap = json['user'] as Map<String, dynamic>?;
    if (accessToken != null && accessToken.isNotEmpty) {
      final session = AuthResult.fromJson(json);
      return RegistrationReceipt(
        userId: userMap?['userId'] as String? ??
            json['userId'] as String? ??
            session.roleProfile.id,
        verificationRequired: false,
        email: userMap?['email'] as String? ??
            (session.roleProfile.email.isNotEmpty
                ? session.roleProfile.email
                : fallbackEmail),
        session: session,
      );
    }

    return RegistrationReceipt(
      userId:
          userMap?['userId'] as String? ??
          json['userId'] as String? ??
          json['id'] as String? ??
          '',
      verificationRequired: json['verificationRequired'] as bool? ?? true,
      email:
          userMap?['email'] as String? ??
          json['email'] as String? ??
          fallbackEmail,
      challengeId: json['challengeId'] as String?,
    );
  }
}

/// Request DTO for OTP verification (`POST /v1/auth/mfa/verify` or OTP verify).
@immutable
final class OtpVerifyRequest {
  const OtpVerifyRequest({
    required this.email,
    required this.code,
    this.challengeId,
  });

  final String email;
  final String code;
  final String? challengeId;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'code': code.trim(),
    if (challengeId != null && challengeId!.isNotEmpty)
      'challengeId': challengeId,
  };
}

/// Request DTO for `POST /v1/auth/recovery/start`.
@immutable
final class RecoveryStartRequest {
  const RecoveryStartRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {'email': email.trim()};
}

/// Response DTO returned by `POST /api/v1/auth/recovery/start`.
@immutable
final class RecoveryStartResponse {
  const RecoveryStartResponse({
    required this.accepted,
    required this.message,
    this.timestampUtc,
  });

  final bool accepted;
  final String message;
  final DateTime? timestampUtc;

  factory RecoveryStartResponse.fromJson(Map<String, dynamic> json) {
    final rawTimestamp = json['timestampUtc'] as String?;
    return RecoveryStartResponse(
      accepted: json['accepted'] as bool? ?? true,
      message: json['message'] as String? ?? '',
      timestampUtc: rawTimestamp != null
          ? DateTime.tryParse(rawTimestamp)
          : null,
    );
  }
}

/// Request DTO for `POST /v1/auth/recovery/complete`.
@immutable
final class RecoveryCompleteRequest {
  const RecoveryCompleteRequest({
    required this.token,
    required this.newPassword,
  });

  final String token;
  final String newPassword;

  Map<String, dynamic> toJson() => {
    'token': token.trim(),
    'newPassword': newPassword,
  };
}

/// Request DTO for `POST /v1/auth/session/refresh`.
@immutable
final class RefreshSessionRequest {
  const RefreshSessionRequest({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => {'refreshToken': refreshToken};
}

/// Authenticated session result issued by backend endpoints (`AuthResult`).
@immutable
final class AuthResult {
  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.userCategory,
    required this.roleProfile,
    this.expiresAtUtc,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime? expiresAtUtc;
  final AuthUserCategory userCategory;
  final UserProfile roleProfile;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final rawExpiry =
        json['expiresAtUtc'] as String? ??
        json['accessTokenExpiresAt'] as String? ??
        json['expiresAt'] as String?;
    final profileMap =
        json['roleProfile'] as Map<String, dynamic>? ??
        json['user'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final rawCategory =
        json['userCategory'] as String? ??
        profileMap['userCategory'] as String? ??
        profileMap['role'] as String?;

    return AuthResult(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresAtUtc: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
      userCategory: AuthUserCategory.fromApi(rawCategory),
      roleProfile: UserProfile.fromJson(profileMap),
    );
  }
}

/// Request DTO for `POST /v1/auth/google/attempts`.
@immutable
final class GoogleAttemptRequest {
  const GoogleAttemptRequest({
    this.clientPlatform = 'FlutterOwner',
    this.requestedCategory = 'OWNER',
    this.returnRoute,
  });

  final String clientPlatform;
  final String requestedCategory;
  final String? returnRoute;

  Map<String, dynamic> toJson() => {
    'clientPlatform': clientPlatform,
    'requestedCategory': requestedCategory,
    if (returnRoute != null && returnRoute!.isNotEmpty)
      'returnRoute': returnRoute,
  };
}

/// Response DTO from `POST /v1/auth/google/attempts`.
@immutable
final class GoogleAttemptReceipt {
  const GoogleAttemptReceipt({
    required this.attemptId,
    required this.state,
    required this.nonce,
    this.expiresAtUtc,
    this.authorizationUrl,
  });

  final String attemptId;
  final String state;
  final String nonce;
  final DateTime? expiresAtUtc;
  final String? authorizationUrl;

  factory GoogleAttemptReceipt.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expiresAtUtc'] as String? ?? json['expiresAt'] as String?;
    return GoogleAttemptReceipt(
      attemptId: json['attemptId'] as String? ?? '',
      state: json['state'] as String? ?? '',
      nonce: json['nonce'] as String? ?? '',
      expiresAtUtc: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
      authorizationUrl: json['authorizationUrl'] as String?,
    );
  }
}

/// Request DTO for `POST /v1/auth/google/exchange`.
@immutable
final class GoogleExchangeRequest {
  const GoogleExchangeRequest({
    required this.attemptId,
    required this.state,
    this.idToken,
    this.authorizationCode,
  });

  final String attemptId;
  final String state;
  final String? idToken;
  final String? authorizationCode;

  Map<String, dynamic> toJson() => {
    'attemptId': attemptId,
    'state': state,
    'clientPlatform': 'FlutterOwner',
    'proof': {
      'proofType':
          (idToken != null && idToken!.isNotEmpty) ? 'IdToken' : 'AuthorizationCode',
      if (idToken != null && idToken!.isNotEmpty) 'idToken': idToken,
      if (authorizationCode != null && authorizationCode!.isNotEmpty)
        'code': authorizationCode,
    },
  };
}

/// Server-resolved outcome of a Google OIDC token exchange.
enum GoogleExchangeOutcome {
  authenticated,
  onboardingRequired,
  accountLinkRequired;

  static GoogleExchangeOutcome fromApi(String? raw) {
    return switch (raw?.trim()) {
      'OnboardingRequired' => GoogleExchangeOutcome.onboardingRequired,
      'AccountLinkRequired' => GoogleExchangeOutcome.accountLinkRequired,
      _ => GoogleExchangeOutcome.authenticated,
    };
  }
}

/// Response DTO from `POST /v1/auth/google/exchange`.
@immutable
final class GoogleExchangeResult {
  const GoogleExchangeResult({
    required this.outcome,
    this.session,
    this.onboardingTicket,
    this.expiresAtUtc,
    this.providerEmail,
    this.providerName,
  });

  final GoogleExchangeOutcome outcome;
  final AuthResult? session;
  final String? onboardingTicket;
  final DateTime? expiresAtUtc;
  final String? providerEmail;
  final String? providerName;

  factory GoogleExchangeResult.fromJson(Map<String, dynamic> json) {
    final rawSession = json['session'] as Map<String, dynamic>?;
    final rawExpiry = json['expiresAtUtc'] as String? ?? json['expiresAt'] as String?;
    return GoogleExchangeResult(
      outcome: GoogleExchangeOutcome.fromApi(json['outcome'] as String?),
      session: rawSession != null ? AuthResult.fromJson(rawSession) : null,
      onboardingTicket: json['onboardingTicket'] as String?,
      expiresAtUtc: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
      providerEmail: json['providerEmail'] as String?,
      providerName: json['providerName'] as String?,
    );
  }
}

/// Request DTO for `POST /v1/auth/google/onboarding/complete`.
@immutable
final class GoogleOnboardingRequest {
  const GoogleOnboardingRequest({
    required this.onboardingTicket,
    this.userCategory = 'OWNER',
    required this.name,
    this.phone = '',
    this.consentVersion = 'v1.0',
  });

  final String onboardingTicket;
  final String userCategory;
  final String name;
  final String phone;
  final String consentVersion;

  Map<String, dynamic> toJson() => {
    'onboardingTicket': onboardingTicket,
    'userCategory': userCategory,
    'profile': {
      'name': name.trim(),
      if (phone.trim().isNotEmpty) 'phone': phone.trim(),
    },
    'consentVersion': consentVersion,
  };
}

/// Response DTO from `POST /v1/auth/google/onboarding/complete`.
@immutable
final class GoogleOnboardingReceipt {
  const GoogleOnboardingReceipt({
    required this.userId,
    required this.userCategory,
    required this.onboardingState,
    this.session,
  });

  final String userId;
  final AuthUserCategory userCategory;
  final String onboardingState;
  final AuthResult? session;

  factory GoogleOnboardingReceipt.fromJson(Map<String, dynamic> json) {
    final rawSession = json['session'] as Map<String, dynamic>?;
    return GoogleOnboardingReceipt(
      userId: json['userId'] as String? ?? '',
      userCategory: AuthUserCategory.fromApi(json['userCategory'] as String?),
      onboardingState: json['onboardingState'] as String? ?? '',
      session: rawSession != null ? AuthResult.fromJson(rawSession) : null,
    );
  }
}
