/// Validation failure codes mapped to localized copy in the presentation layer.
enum AuthValidationError {
  requiredField,
  invalidEmail,
  invalidIdentifier,
  nameTooShort,
  passwordTooShort,
  passwordTooShortStrong,
  passwordMismatch,
  invalidOtp,
  invalidPhone,
  invalidRecoveryToken,
  consentRequired,
}

/// Pure, framework-independent form validators for `AuthWorkspaceScreen`.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneDigitsRegex = RegExp(r'^[0-9]{9,15}$');
  static final RegExp _otpRegex = RegExp(r'^[0-9]{6}$');

  static AuthValidationError? validateLoginIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (_emailRegex.hasMatch(trimmed)) {
      return null;
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s+\-()]'), '');
    if (_phoneDigitsRegex.hasMatch(digitsOnly)) {
      return null;
    }
    return AuthValidationError.invalidIdentifier;
  }

  static AuthValidationError? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return AuthValidationError.invalidEmail;
    }
    return null;
  }

  static AuthValidationError? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (trimmed.length < 2) {
      return AuthValidationError.nameTooShort;
    }
    return null;
  }

  static AuthValidationError? validatePassword(
    String? value, {
    bool requireStrong = false,
  }) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (requireStrong && raw.length < 8) {
      return AuthValidationError.passwordTooShortStrong;
    }
    if (!requireStrong && raw.length < 6) {
      return AuthValidationError.passwordTooShort;
    }
    return null;
  }

  static AuthValidationError? validateConfirmPassword(
    String? value,
    String password,
  ) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (raw != password) {
      return AuthValidationError.passwordMismatch;
    }
    return null;
  }

  static AuthValidationError? validateOtp(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (!_otpRegex.hasMatch(trimmed)) {
      return AuthValidationError.invalidOtp;
    }
    return null;
  }

  static AuthValidationError? validateOptionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s+\-()]'), '');
    if (!_phoneDigitsRegex.hasMatch(digitsOnly)) {
      return AuthValidationError.invalidPhone;
    }
    return null;
  }

  static AuthValidationError? validateRecoveryToken(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.requiredField;
    }
    if (trimmed.length < 6) {
      return AuthValidationError.invalidRecoveryToken;
    }
    return null;
  }
}
