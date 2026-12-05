import '../models/user_profile.dart';

/// Contract for Owner profile & localization preferences (`OWN-SCR-033`).
abstract interface class AccountRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? address,
    String? nicNumber,
    String? profilePhoto,
  });

  Future<UserProfile> updateLanguage(String localeCode);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
