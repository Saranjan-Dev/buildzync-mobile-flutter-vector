import '../../../core/network/api_envelope.dart';
import '../../../core/network/api_exception.dart';
import '../../../data/models/user_profile.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

/// Temporary swappable stub implementation of [AuthRepository] for local UI
/// verification until the .NET JWT + Google OIDC backend is wired in.
///
/// Deterministic test triggers:
/// - `signIn`:
///   - `suspended@buildzync.lk` -> throws [ForbiddenException] (403)
///   - `contractor@buildzync.lk` -> returns [AuthUserCategory.contractorPm] (role-guard test)
///   - password `wrong` or `wrongpass` -> throws [UnauthorizedException] (401)
/// - `registerOwner`:
///   - `existing@buildzync.lk` -> throws [ConflictException] (409)
/// - `verifyOtp`:
///   - `000000` -> throws [ValidationException] (422)
/// - `exchangeGoogleProof`:
///   - `idToken` containing `new_user` -> `GoogleExchangeOutcome.onboardingRequired`
///   - `idToken` containing `conflict` -> `GoogleExchangeOutcome.accountLinkRequired`
final class StubAuthRepository implements AuthRepository {
  StubAuthRepository({
    this.simulatedLatency = const Duration(milliseconds: 250),
  });

  final Duration simulatedLatency;

  UserProfile _currentProfile = const UserProfile(
    id: 'own_stub_001',
    name: 'Kasun Perera',
    email: 'kasun@buildzync.lk',
    phone: '+94 77 450 2210',
    address: 'Colombo 05',
    preferredLanguage: 'en',
    isAuthenticated: true,
    isGuest: false,
  );

  String _pendingName = 'Kasun Perera';
  String _pendingEmail = 'kasun@buildzync.lk';
  String _pendingPhone = '+94 77 450 2210';

  Future<void> _delay() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }

  @override
  Future<AuthResult> signIn(SignInRequest request) async {
    await _delay();
    final identifier = request.email.trim().toLowerCase();

    if (identifier == 'suspended@buildzync.lk') {
      throw const ForbiddenException(
        message: 'This account has been suspended. Contact BuildZync support.',
      );
    }

    if (request.password == 'wrong' || request.password == 'wrongpass') {
      throw const UnauthorizedException(
        message: 'Invalid email/mobile or password.',
      );
    }

    if (identifier == 'contractor@buildzync.lk') {
      return AuthResult(
        accessToken: 'stub.jwt.contractor.access',
        refreshToken: 'stub.jwt.contractor.refresh',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
        userCategory: AuthUserCategory.contractorPm,
        roleProfile: UserProfile(
          id: 'pm_stub_001',
          name: 'Nimal Rohana',
          email: identifier,
          phone: '+94 71 900 1122',
          isAuthenticated: true,
          isGuest: false,
        ),
      );
    }

    final displayName = identifier.contains('@')
        ? _nameFromEmail(identifier)
        : 'Kasun Perera';
    final profile = UserProfile(
      id: 'own_stub_001',
      name: displayName,
      email: identifier.contains('@') ? identifier : 'kasun@buildzync.lk',
      phone: identifier.contains('@') ? '+94 77 450 2210' : identifier,
      address: 'Colombo 05',
      preferredLanguage: _currentProfile.preferredLanguage,
      isAuthenticated: true,
      isGuest: false,
    );
    _currentProfile = profile;

    return AuthResult(
      accessToken: 'stub.jwt.owner.access',
      refreshToken: 'stub.jwt.owner.refresh',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
      userCategory: AuthUserCategory.owner,
      roleProfile: profile,
    );
  }

  @override
  Future<RegistrationReceipt> registerOwner(
    OwnerRegistrationRequest request,
  ) async {
    await _delay();
    final email = request.email.trim().toLowerCase();

    if (email == 'existing@buildzync.lk') {
      throw const ConflictException(
        message: 'An Owner account with this email already exists.',
      );
    }

    _pendingName = request.name.trim();
    _pendingEmail = email;
    _pendingPhone = request.phone.trim();

    return RegistrationReceipt(
      userId: 'own_pending_001',
      verificationRequired: true,
      email: email,
      challengeId: 'otp_chal_stub_001',
    );
  }

  @override
  Future<AuthResult> verifyOtp(OtpVerifyRequest request) async {
    await _delay();
    final code = request.code.trim();
    if (code == '000000' || code.length != 6) {
      throw const ValidationException(
        message: 'Invalid or expired verification code. Please try again.',
      );
    }

    final email = request.email.trim().isNotEmpty
        ? request.email.trim()
        : _pendingEmail;
    final profile = UserProfile(
      id: 'own_stub_002',
      name: _pendingName.isNotEmpty ? _pendingName : _nameFromEmail(email),
      email: email,
      phone: _pendingPhone,
      preferredLanguage: _currentProfile.preferredLanguage,
      isAuthenticated: true,
      isGuest: false,
    );
    _currentProfile = profile;

    return AuthResult(
      accessToken: 'stub.jwt.owner.verified.access',
      refreshToken: 'stub.jwt.owner.verified.refresh',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
      userCategory: AuthUserCategory.owner,
      roleProfile: profile,
    );
  }

  @override
  Future<RegistrationReceipt> resendOtp({
    required String email,
    String? challengeId,
  }) async {
    await _delay();
    return RegistrationReceipt(
      userId: 'own_pending_001',
      verificationRequired: true,
      email: email.trim(),
      challengeId: challengeId ?? 'otp_chal_stub_002',
    );
  }

  @override
  Future<RecoveryStartResponse> startRecovery(
    RecoveryStartRequest request,
  ) async {
    await _delay();
    return RecoveryStartResponse(
      accepted: true,
      message:
          'If an eligible account exists for this email address, password recovery instructions have been issued.',
      timestampUtc: DateTime.now().toUtc(),
    );
  }

  @override
  Future<CommandReceipt> completeRecovery(
    RecoveryCompleteRequest request,
  ) async {
    await _delay();
    final trimmedToken = request.token.trim();
    if (trimmedToken.isEmpty ||
        trimmedToken.length < 6 ||
        trimmedToken.toLowerCase() == 'invalid') {
      throw const UnauthorizedException(
        message: 'Invalid or expired password recovery token.',
      );
    }
    if (request.newPassword.length < 8) {
      throw const ValidationException(
        message: 'Password must be at least 8 characters.',
      );
    }
    return CommandReceipt(
      id: _currentProfile.id,
      status: 'PasswordRecovered',
      rowVersion: 2,
      timestampUtc: DateTime.now().toUtc(),
    );
  }

  @override
  Future<AuthResult> refreshSession(RefreshSessionRequest request) async {
    await _delay();
    if (request.refreshToken.isEmpty) {
      throw const UnauthorizedException(
        message: 'Refresh token missing or expired.',
      );
    }
    return AuthResult(
      accessToken: 'stub.jwt.owner.refreshed.access',
      refreshToken: 'stub.jwt.owner.refreshed.refresh',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
      userCategory: AuthUserCategory.owner,
      roleProfile: _currentProfile,
    );
  }

  @override
  Future<void> signOut() async {
    await _delay();
  }

  @override
  Future<UserProfile> fetchCurrentProfile() async {
    await _delay();
    return _currentProfile;
  }

  @override
  Future<GoogleAttemptReceipt> startGoogleAttempt(
    GoogleAttemptRequest request,
  ) async {
    await _delay();
    return GoogleAttemptReceipt(
      attemptId: 'g_att_stub_001',
      state: 'stub_state_001',
      nonce: 'stub_nonce_001',
      expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 5)),
    );
  }

  @override
  Future<GoogleExchangeResult> exchangeGoogleProof(
    GoogleExchangeRequest request,
  ) async {
    await _delay();
    final token = request.idToken ?? '';

    if (token.contains('conflict')) {
      return GoogleExchangeResult(
        outcome: GoogleExchangeOutcome.accountLinkRequired,
        providerEmail: 'kasun@gmail.com',
        providerName: 'Kasun Perera',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      );
    }

    if (token.contains('new_user')) {
      return GoogleExchangeResult(
        outcome: GoogleExchangeOutcome.onboardingRequired,
        onboardingTicket: 'onb_ticket_stub_001',
        providerEmail: 'new.owner@gmail.com',
        providerName: 'Amaya Silva',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
      );
    }

    final profile = const UserProfile(
      id: 'own_google_stub_001',
      name: 'Kasun Perera (Google)',
      email: 'kasun.owner@gmail.com',
      phone: '+94 77 450 2210',
      preferredLanguage: 'en',
      isAuthenticated: true,
      isGuest: false,
    );
    _currentProfile = profile;

    return GoogleExchangeResult(
      outcome: GoogleExchangeOutcome.authenticated,
      session: AuthResult(
        accessToken: 'stub.jwt.google.access',
        refreshToken: 'stub.jwt.google.refresh',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
        userCategory: AuthUserCategory.owner,
        roleProfile: profile,
      ),
      providerEmail: profile.email,
      providerName: profile.name,
    );
  }

  @override
  Future<GoogleOnboardingReceipt> completeGoogleOnboarding(
    GoogleOnboardingRequest request,
  ) async {
    await _delay();
    if (request.onboardingTicket.isEmpty) {
      throw const ValidationException(
        message: 'Google onboarding ticket has expired. Please try again.',
      );
    }

    final profile = UserProfile(
      id: 'own_google_stub_002',
      name: request.name.trim(),
      email: 'new.owner@gmail.com',
      phone: request.phone.trim(),
      preferredLanguage: _currentProfile.preferredLanguage,
      isAuthenticated: true,
      isGuest: false,
    );
    _currentProfile = profile;

    return GoogleOnboardingReceipt(
      userId: profile.id,
      userCategory: AuthUserCategory.owner,
      onboardingState: 'Completed',
      session: AuthResult(
        accessToken: 'stub.jwt.google.onboarded.access',
        refreshToken: 'stub.jwt.google.onboarded.refresh',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 15)),
        userCategory: AuthUserCategory.owner,
        roleProfile: profile,
      ),
    );
  }

  String _nameFromEmail(String email) {
    final prefix = email.split('@').first;
    if (prefix.isEmpty) return 'Project Owner';
    final parts = prefix.split(RegExp(r'[._-]+'));
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }
}
