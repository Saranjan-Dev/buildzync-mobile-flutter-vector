import '../../core/network/api_client.dart';
import '../models/user_profile.dart';
import 'account_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [AccountRepository].
final class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile> getProfile() {
    return _client.get<UserProfile>(
      '/auth/me',
      parser: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? address,
    String? nicNumber,
    String? profilePhoto,
  }) {
    return _client.patch<UserProfile>(
      '/auth/me',
      data: {
        'fullName': name.trim(),
        'phone': phone.trim(),
        if (address != null) 'address': address.trim(),
        'profilePhotoUrl': ?profilePhoto,
      },
      parser: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<UserProfile> updateLanguage(String localeCode) {
    return _client.patch<UserProfile>(
      '/auth/me',
      data: {'preferredLocale': localeCode},
      parser: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _client.post<void>(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      parser: (_) {},
    );
  }
}
