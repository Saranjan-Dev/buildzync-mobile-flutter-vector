import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../application/auth_notifier.dart';
import '../application/auth_state.dart';
import '../domain/auth_validators.dart';
import 'widgets/auth_background.dart';
import 'widgets/auth_brand_emblem.dart';
import 'widgets/google_sign_in_button.dart';

/// Supported query modes for `OWN-SCR-004` (`/auth?mode=...`).
enum AuthWorkspaceMode {
  login,
  register,
  otp,
  recovery,
  resetPassword;

  static AuthWorkspaceMode fromQuery(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'register' => AuthWorkspaceMode.register,
      'otp' => AuthWorkspaceMode.otp,
      'recovery' => AuthWorkspaceMode.recovery,
      'reset-password' ||
      'reset' ||
      'recovery-complete' => AuthWorkspaceMode.resetPassword,
      _ => AuthWorkspaceMode.login,
    };
  }
}

/// `OWN-SCR-004` — Unified Owner Auth Workspace
/// (`login`, `register`, `otp`, `recovery`, `reset-password`).
class AuthWorkspaceScreen extends ConsumerStatefulWidget {
  const AuthWorkspaceScreen({
    super.key,
    this.initialMode = 'login',
    this.redirectFrom,
    this.initialToken,
  });

  final String initialMode;
  final String? redirectFrom;
  final String? initialToken;

  @override
  ConsumerState<AuthWorkspaceScreen> createState() =>
      _AuthWorkspaceScreenState();
}

class _AuthWorkspaceScreenState extends ConsumerState<AuthWorkspaceScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _recoveryFormKey = GlobalKey<FormState>();
  final _resetPasswordFormKey = GlobalKey<FormState>();
  final _googleOnboardingFormKey = GlobalKey<FormState>();

  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();

  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmPasswordCtrl = TextEditingController();

  final _otpCtrl = TextEditingController();
  final _recoveryEmailCtrl = TextEditingController();
  final _resetTokenCtrl = TextEditingController();
  final _resetNewPasswordCtrl = TextEditingController();
  final _resetConfirmPasswordCtrl = TextEditingController();

  final _googleNameCtrl = TextEditingController();
  final _googlePhoneCtrl = TextEditingController();

  late AuthWorkspaceMode _mode;
  bool _obscureLoginPassword = true;
  bool _obscureRegisterPassword = true;
  bool _obscureConfirmPassword = true;
  bool _obscureResetPassword = true;
  bool _obscureResetConfirmPassword = true;
  bool _googleConsentAccepted = false;
  bool _showGoogleConsentError = false;

  int _resendCooldownSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _mode = AuthWorkspaceMode.fromQuery(widget.initialMode);
    if (widget.initialToken != null && widget.initialToken!.trim().isNotEmpty) {
      _resetTokenCtrl.text = widget.initialToken!.trim();
    }
    if (SessionNotifier.isSafeInternalRoute(widget.redirectFrom)) {
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(sessionProvider.notifier)
            .setIntendedRoute(widget.redirectFrom!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant AuthWorkspaceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMode != widget.initialMode ||
        oldWidget.initialToken != widget.initialToken) {
      setState(() {
        if (oldWidget.initialMode != widget.initialMode) {
          _mode = AuthWorkspaceMode.fromQuery(widget.initialMode);
        }
        if (oldWidget.initialToken != widget.initialToken &&
            widget.initialToken != null &&
            widget.initialToken!.trim().isNotEmpty) {
          _resetTokenCtrl.text = widget.initialToken!.trim();
        }
      });
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmPasswordCtrl.dispose();
    _otpCtrl.dispose();
    _recoveryEmailCtrl.dispose();
    _resetTokenCtrl.dispose();
    _resetNewPasswordCtrl.dispose();
    _resetConfirmPasswordCtrl.dispose();
    _googleNameCtrl.dispose();
    _googlePhoneCtrl.dispose();
    super.dispose();
  }

  void _switchMode(AuthWorkspaceMode nextMode, {bool clearFeedback = true}) {
    if (clearFeedback) {
      ref.read(authNotifierProvider.notifier).clearFeedback();
    }
    setState(() {
      _mode = nextMode;
    });
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() {
      _resendCooldownSeconds = 45;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _resendCooldownSeconds = 0;
        });
      } else {
        setState(() {
          _resendCooldownSeconds -= 1;
        });
      }
    });
  }

  void _navigateAfterAuth() {
    if (!mounted) return;
    final session = ref.read(sessionProvider);
    final candidate =
        SessionNotifier.isSafeInternalRoute(widget.redirectFrom)
        ? widget.redirectFrom!
        : (SessionNotifier.isSafeInternalRoute(session.intendedRoute)
              ? session.intendedRoute!
              : AppRoutes.home);
    ref.read(sessionProvider.notifier).clearIntendedRoute();
    context.go(candidate);
  }

  Future<void> _handleSignIn() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    final success = await ref
        .read(authNotifierProvider.notifier)
        .signIn(
          email: _loginEmailCtrl.text,
          password: _loginPasswordCtrl.text,
        );
    if (success) {
      _navigateAfterAuth();
    }
  }

  Future<void> _handleRegister() async {
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    final sent = await ref
        .read(authNotifierProvider.notifier)
        .registerOwner(
          name: _regNameCtrl.text,
          email: _regEmailCtrl.text,
          phone: _regPhoneCtrl.text,
          password: _regPasswordCtrl.text,
        );
    if (sent && mounted) {
      if (ref.read(authNotifierProvider).status == AuthStatus.authenticated) {
        _navigateAfterAuth();
        return;
      }
      _otpCtrl.clear();
      _startResendCooldown();
      _switchMode(AuthWorkspaceMode.otp, clearFeedback: false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (!(_otpFormKey.currentState?.validate() ?? false)) return;
    final verified = await ref
        .read(authNotifierProvider.notifier)
        .verifyOtp(code: _otpCtrl.text);
    if (verified) {
      _navigateAfterAuth();
    }
  }

  Future<void> _handleResendOtp() async {
    if (_resendCooldownSeconds > 0) return;
    final sent = await ref.read(authNotifierProvider.notifier).resendOtp();
    if (sent && mounted) {
      _startResendCooldown();
    }
  }

  Future<void> _handleRecovery() async {
    if (!(_recoveryFormKey.currentState?.validate() ?? false)) return;
    final sent = await ref
        .read(authNotifierProvider.notifier)
        .requestPasswordRecovery(identifier: _recoveryEmailCtrl.text);
    if (sent && mounted) {
      _resetNewPasswordCtrl.clear();
      _resetConfirmPasswordCtrl.clear();
      _switchMode(AuthWorkspaceMode.resetPassword, clearFeedback: false);
    }
  }

  Future<void> _handleCompleteRecovery() async {
    if (!(_resetPasswordFormKey.currentState?.validate() ?? false)) return;
    final pendingEmail = ref.read(authNotifierProvider).pendingEmail;
    final completed = await ref
        .read(authNotifierProvider.notifier)
        .completePasswordRecovery(
          token: _resetTokenCtrl.text,
          newPassword: _resetNewPasswordCtrl.text,
        );
    if (completed && mounted) {
      _resetTokenCtrl.clear();
      _resetNewPasswordCtrl.clear();
      _resetConfirmPasswordCtrl.clear();
      if (_loginEmailCtrl.text.trim().isEmpty &&
          pendingEmail != null &&
          pendingEmail.isNotEmpty) {
        _loginEmailCtrl.text = pendingEmail;
      }
      _switchMode(AuthWorkspaceMode.login, clearFeedback: false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final session = ref.read(sessionProvider);
    final returnRoute =
        SessionNotifier.isSafeInternalRoute(widget.redirectFrom)
        ? widget.redirectFrom
        : session.intendedRoute;
    final authenticated = await ref
        .read(authNotifierProvider.notifier)
        .signInWithGoogle(returnRoute: returnRoute);
    if (!mounted) return;
    if (authenticated) {
      _navigateAfterAuth();
      return;
    }
    final nextState = ref.read(authNotifierProvider);
    if (nextState.status == AuthStatus.googleOnboardingRequired) {
      _googleNameCtrl.text = nextState.pendingGoogleName ?? '';
      _googlePhoneCtrl.clear();
      setState(() {
        _googleConsentAccepted = false;
        _showGoogleConsentError = false;
      });
    }
  }

  Future<void> _handleCompleteGoogleOnboarding() async {
    final formValid = _googleOnboardingFormKey.currentState?.validate() ?? false;
    if (!_googleConsentAccepted) {
      setState(() {
        _showGoogleConsentError = true;
      });
    }
    if (!formValid || !_googleConsentAccepted) return;

    final completed = await ref
        .read(authNotifierProvider.notifier)
        .completeGoogleOnboarding(
          name: _googleNameCtrl.text,
          phone: _googlePhoneCtrl.text,
          consentAccepted: _googleConsentAccepted,
        );
    if (completed) {
      _navigateAfterAuth();
    }
  }

  String? _mapValidationError(
    AuthValidationError? error,
    AppStrings strings,
  ) {
    if (error == null) return null;
    return switch (error) {
      AuthValidationError.requiredField => strings.errorRequiredField,
      AuthValidationError.invalidEmail => strings.errorInvalidEmail,
      AuthValidationError.invalidIdentifier => strings.errorInvalidIdentifier,
      AuthValidationError.nameTooShort => strings.errorNameTooShort,
      AuthValidationError.passwordTooShort => strings.errorPasswordTooShort,
      AuthValidationError.passwordTooShortStrong =>
        strings.errorPasswordTooShortStrong,
      AuthValidationError.passwordMismatch => strings.errorPasswordMismatch,
      AuthValidationError.invalidOtp => strings.errorInvalidOtp,
      AuthValidationError.invalidPhone => strings.errorInvalidPhone,
      AuthValidationError.invalidRecoveryToken =>
        strings.errorInvalidRecoveryToken,
      AuthValidationError.consentRequired => strings.errorConsentRequired,
    };
  }

  @override
  Widget build(BuildContext context) {
    final localeCode = ref.watch(sessionProvider.select((s) => s.localeCode));
    final activeLocale = AppLocale.fromCode(localeCode);
    final strings = AppStrings.of(localeCode);
    final authState = ref.watch(authNotifierProvider);
    final isGoogleOnboarding =
        authState.status == AuthStatus.googleOnboardingRequired;

    final (title, subtitle) = _resolveHeaderCopy(
      strings,
      isGoogleOnboarding: isGoogleOnboarding,
    );

    return AuthBackground(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('auth_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (isGoogleOnboarding) {
              ref.read(authNotifierProvider.notifier).cancelGoogleFlow();
              return;
            }
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.welcome);
            }
          },
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.space12),
            child: TextButton.icon(
              key: const Key('auth_language_button'),
              onPressed: () => context.push(AppRoutes.language),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textOnDark,
              ),
              icon: const Icon(Icons.translate_rounded, size: 18),
              label: Text(activeLocale.shortCode),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: AuthBrandEmblem(compact: true, showOwnerBadge: false),
          ),
          const SizedBox(height: AppTokens.space20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.mainScreenHeading,
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.secondaryBody,
          ),
          const SizedBox(height: AppTokens.space20),
          if (authState.errorMessage != null) ...[
            _FeedbackBanner(
              key: const Key('auth_error_banner'),
              message: authState.errorMessage!,
              traceId: authState.errorTraceId,
              isError: true,
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          if (authState.infoMessage != null) ...[
            _FeedbackBanner(
              key: const Key('auth_info_banner'),
              message: authState.infoMessage!,
              isError: false,
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space20),
              child: isGoogleOnboarding
                  ? _buildGoogleOnboardingForm(strings, authState)
                  : switch (_mode) {
                      AuthWorkspaceMode.login => _buildLoginForm(
                        strings,
                        authState,
                      ),
                      AuthWorkspaceMode.register => _buildRegisterForm(
                        strings,
                        authState,
                      ),
                      AuthWorkspaceMode.otp => _buildOtpForm(
                        strings,
                        authState,
                      ),
                      AuthWorkspaceMode.recovery => _buildRecoveryForm(
                        strings,
                        authState,
                      ),
                      AuthWorkspaceMode.resetPassword =>
                        _buildResetPasswordForm(strings, authState),
                    },
            ),
          ),
        ],
      ),
    );
  }

  (String, String) _resolveHeaderCopy(
    AppStrings strings, {
    required bool isGoogleOnboarding,
  }) {
    if (isGoogleOnboarding) {
      return (
        strings.authGoogleOnboardingTitle,
        strings.authGoogleOnboardingSubtitle,
      );
    }
    return switch (_mode) {
      AuthWorkspaceMode.login => (
        strings.authLoginTitle,
        strings.authLoginSubtitle,
      ),
      AuthWorkspaceMode.register => (
        strings.authRegisterTitle,
        strings.authRegisterSubtitle,
      ),
      AuthWorkspaceMode.otp => (strings.authOtpTitle, strings.authOtpSubtitle),
      AuthWorkspaceMode.recovery => (
        strings.authRecoveryTitle,
        strings.authRecoverySubtitle,
      ),
      AuthWorkspaceMode.resetPassword => (
        strings.authResetPasswordTitle,
        strings.authResetPasswordSubtitle,
      ),
    };
  }

  Widget _buildLoginForm(AppStrings strings, AuthState authState) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('login_identifier_field'),
            controller: _loginEmailCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            decoration: InputDecoration(
              labelText: strings.emailOrMobileLabel,
              hintText: strings.emailOrMobileHint,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateLoginIdentifier(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('login_password_field'),
            controller: _loginPasswordCtrl,
            enabled: !authState.isLoading,
            obscureText: _obscureLoginPassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _handleSignIn(),
            decoration: InputDecoration(
              labelText: strings.passwordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                key: const Key('login_password_visibility_toggle'),
                onPressed: () {
                  setState(() {
                    _obscureLoginPassword = !_obscureLoginPassword;
                  });
                },
                icon: Icon(
                  _obscureLoginPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validatePassword(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('login_forgot_password_button'),
              onPressed: authState.isLoading
                  ? null
                  : () => _switchMode(AuthWorkspaceMode.recovery),
              child: Text(strings.forgotPassword),
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          ElevatedButton(
            key: const Key('login_submit_button'),
            onPressed: authState.isLoading ? null : _handleSignIn,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.signIn),
          ),
          const SizedBox(height: AppTokens.space16),
          _OrDivider(label: strings.orDivider),
          const SizedBox(height: AppTokens.space16),
          GoogleSignInButton(
            key: const Key('login_google_button'),
            label: strings.continueWithGoogle,
            isLoading: authState.isLoading,
            onPressed: _handleGoogleSignIn,
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  strings.noAccountPrompt,
                  style: AppTypography.secondaryBody,
                ),
              ),
              TextButton(
                key: const Key('login_switch_to_register_button'),
                onPressed: authState.isLoading
                    ? null
                    : () => _switchMode(AuthWorkspaceMode.register),
                child: Text(strings.createAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(AppStrings strings, AuthState authState) {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('register_name_field'),
            controller: _regNameCtrl,
            enabled: !authState.isLoading,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            decoration: InputDecoration(
              labelText: strings.fullNameLabel,
              hintText: strings.fullNameHint,
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateFullName(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('register_email_field'),
            controller: _regEmailCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: strings.emailLabel,
              hintText: strings.emailHint,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateEmail(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('register_phone_field'),
            controller: _regPhoneCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            decoration: InputDecoration(
              labelText: strings.phoneOptionalLabel,
              hintText: strings.phoneHint,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateOptionalPhone(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('register_password_field'),
            controller: _regPasswordCtrl,
            enabled: !authState.isLoading,
            obscureText: _obscureRegisterPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: strings.createPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                key: const Key('register_password_visibility_toggle'),
                onPressed: () {
                  setState(() {
                    _obscureRegisterPassword = !_obscureRegisterPassword;
                  });
                },
                icon: Icon(
                  _obscureRegisterPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validatePassword(value, requireStrong: true),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('register_confirm_password_field'),
            controller: _regConfirmPasswordCtrl,
            enabled: !authState.isLoading,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleRegister(),
            decoration: InputDecoration(
              labelText: strings.confirmPasswordLabel,
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                key: const Key('register_confirm_visibility_toggle'),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateConfirmPassword(
                value,
                _regPasswordCtrl.text,
              ),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          ElevatedButton(
            key: const Key('register_submit_button'),
            onPressed: authState.isLoading ? null : _handleRegister,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.createAccountAndSendOtp),
          ),
          const SizedBox(height: AppTokens.space16),
          _OrDivider(label: strings.orDivider),
          const SizedBox(height: AppTokens.space16),
          GoogleSignInButton(
            key: const Key('register_google_button'),
            label: strings.continueWithGoogle,
            isLoading: authState.isLoading,
            onPressed: _handleGoogleSignIn,
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  strings.alreadyHaveAccountPrompt,
                  style: AppTypography.secondaryBody,
                ),
              ),
              TextButton(
                key: const Key('register_switch_to_login_button'),
                onPressed: authState.isLoading
                    ? null
                    : () => _switchMode(AuthWorkspaceMode.login),
                child: Text(strings.signIn),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpForm(AppStrings strings, AuthState authState) {
    final pendingEmail = authState.pendingEmail?.isNotEmpty == true
        ? authState.pendingEmail!
        : _regEmailCtrl.text.trim();

    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pendingEmail.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Text(
                '${strings.otpSentTo}: $pendingEmail',
                style: AppTypography.secondaryBody.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          TextFormField(
            key: const Key('otp_code_field'),
            controller: _otpCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: AppTypography.sectionHeading.copyWith(letterSpacing: 6),
            onFieldSubmitted: (_) => _handleVerifyOtp(),
            decoration: InputDecoration(
              labelText: strings.otpCodeLabel,
              hintText: '● ● ● ● ● ●',
              counterText: '',
            ),
            validator: (value) =>
                _mapValidationError(AuthValidators.validateOtp(value), strings),
          ),
          const SizedBox(height: AppTokens.space16),
          ElevatedButton(
            key: const Key('otp_verify_button'),
            onPressed: authState.isLoading ? null : _handleVerifyOtp,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.verifyAndContinue),
          ),
          const SizedBox(height: AppTokens.space12),
          OutlinedButton(
            key: const Key('otp_resend_button'),
            onPressed: (authState.isLoading || _resendCooldownSeconds > 0)
                ? null
                : _handleResendOtp,
            child: Text(
              _resendCooldownSeconds > 0
                  ? '${strings.resendInSeconds} ${_resendCooldownSeconds}s'
                  : strings.resendCode,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          TextButton(
            key: const Key('otp_back_to_register_button'),
            onPressed: authState.isLoading
                ? null
                : () => _switchMode(AuthWorkspaceMode.register),
            child: Text(strings.backToRegister),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryForm(AppStrings strings, AuthState authState) {
    return Form(
      key: _recoveryFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('recovery_identifier_field'),
            controller: _recoveryEmailCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onFieldSubmitted: (_) => _handleRecovery(),
            decoration: InputDecoration(
              labelText: strings.emailLabel,
              hintText: strings.emailHint,
              prefixIcon: const Icon(Icons.mark_email_read_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateEmail(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          ElevatedButton(
            key: const Key('recovery_submit_button'),
            onPressed: authState.isLoading ? null : _handleRecovery,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.sendRecoveryCode),
          ),
          const SizedBox(height: AppTokens.space12),
          TextButton(
            key: const Key('recovery_enter_token_button'),
            onPressed: authState.isLoading
                ? null
                : () => _switchMode(AuthWorkspaceMode.resetPassword),
            child: Text(strings.haveRecoveryTokenCta),
          ),
          TextButton(
            key: const Key('recovery_back_to_login_button'),
            onPressed: authState.isLoading
                ? null
                : () => _switchMode(AuthWorkspaceMode.login),
            child: Text(strings.backToSignIn),
          ),
        ],
      ),
    );
  }

  Widget _buildResetPasswordForm(AppStrings strings, AuthState authState) {
    final pendingEmail = authState.pendingEmail?.trim() ?? '';

    return Form(
      key: _resetPasswordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pendingEmail.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Text(
                '${strings.otpSentTo}: $pendingEmail',
                style: AppTypography.secondaryBody.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          TextFormField(
            key: const Key('reset_token_field'),
            controller: _resetTokenCtrl,
            enabled: !authState.isLoading,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.recoveryTokenLabel,
              hintText: strings.recoveryTokenHint,
              prefixIcon: const Icon(Icons.vpn_key_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateRecoveryToken(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('reset_new_password_field'),
            controller: _resetNewPasswordCtrl,
            enabled: !authState.isLoading,
            obscureText: _obscureResetPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: strings.newPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                key: const Key('reset_password_visibility_toggle'),
                onPressed: () {
                  setState(() {
                    _obscureResetPassword = !_obscureResetPassword;
                  });
                },
                icon: Icon(
                  _obscureResetPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validatePassword(value, requireStrong: true),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('reset_confirm_password_field'),
            controller: _resetConfirmPasswordCtrl,
            enabled: !authState.isLoading,
            obscureText: _obscureResetConfirmPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleCompleteRecovery(),
            decoration: InputDecoration(
              labelText: strings.confirmPasswordLabel,
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                key: const Key('reset_confirm_visibility_toggle'),
                onPressed: () {
                  setState(() {
                    _obscureResetConfirmPassword =
                        !_obscureResetConfirmPassword;
                  });
                },
                icon: Icon(
                  _obscureResetConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateConfirmPassword(
                value,
                _resetNewPasswordCtrl.text,
              ),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          ElevatedButton(
            key: const Key('reset_submit_button'),
            onPressed: authState.isLoading ? null : _handleCompleteRecovery,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.completePasswordReset),
          ),
          const SizedBox(height: AppTokens.space12),
          TextButton(
            key: const Key('reset_request_new_token_button'),
            onPressed: authState.isLoading
                ? null
                : () => _switchMode(AuthWorkspaceMode.recovery),
            child: Text(strings.requestNewRecoveryTokenCta),
          ),
          TextButton(
            key: const Key('reset_back_to_login_button'),
            onPressed: authState.isLoading
                ? null
                : () => _switchMode(AuthWorkspaceMode.login),
            child: Text(strings.backToSignIn),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleOnboardingForm(AppStrings strings, AuthState authState) {
    return Form(
      key: _googleOnboardingFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (authState.pendingGoogleEmail != null &&
              authState.pendingGoogleEmail!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: AppColors.neutralLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
              child: Text(
                authState.pendingGoogleEmail!,
                style: AppTypography.secondaryBody.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          TextFormField(
            key: const Key('google_onboarding_name_field'),
            controller: _googleNameCtrl,
            enabled: !authState.isLoading,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: strings.fullNameLabel,
              hintText: strings.fullNameHint,
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateFullName(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          TextFormField(
            key: const Key('google_onboarding_phone_field'),
            controller: _googlePhoneCtrl,
            enabled: !authState.isLoading,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: strings.phoneOptionalLabel,
              hintText: strings.phoneHint,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            validator: (value) => _mapValidationError(
              AuthValidators.validateOptionalPhone(value),
              strings,
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          CheckboxListTile(
            key: const Key('google_onboarding_consent_checkbox'),
            value: _googleConsentAccepted,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: authState.isLoading
                ? null
                : (checked) {
                    setState(() {
                      _googleConsentAccepted = checked ?? false;
                      if (_googleConsentAccepted) {
                        _showGoogleConsentError = false;
                      }
                    });
                  },
            title: Text(
              strings.googleConsentLabel,
              style: AppTypography.secondaryBody,
            ),
          ),
          if (_showGoogleConsentError) ...[
            Text(
              strings.errorConsentRequired,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: AppTokens.space8),
          ],
          const SizedBox(height: AppTokens.space12),
          ElevatedButton(
            key: const Key('google_onboarding_submit_button'),
            onPressed: authState.isLoading
                ? null
                : _handleCompleteGoogleOnboarding,
            child: authState.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.textOnDark,
                    ),
                  )
                : Text(strings.completeGoogleSetup),
          ),
          const SizedBox(height: AppTokens.space8),
          TextButton(
            key: const Key('google_onboarding_cancel_button'),
            onPressed: authState.isLoading
                ? null
                : () => ref
                      .read(authNotifierProvider.notifier)
                      .cancelGoogleFlow(),
            child: Text(strings.useEmailPasswordInstead),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.cardBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
          child: Text(label, style: AppTypography.caption),
        ),
        const Expanded(child: Divider(color: AppColors.cardBorder)),
      ],
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    super.key,
    required this.message,
    required this.isError,
    this.traceId,
  });

  final String message;
  final bool isError;
  final String? traceId;

  @override
  Widget build(BuildContext context) {
    final bgColor = isError ? AppColors.errorLight : AppColors.successLight;
    final fgColor = isError ? AppColors.error : AppColors.successBadgeText;
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
        border: Border.all(color: fgColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fgColor),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppTypography.secondaryBody.copyWith(color: fgColor),
                ),
                if (traceId != null && traceId!.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    'Ref: $traceId',
                    style: AppTypography.micro.copyWith(color: fgColor),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
