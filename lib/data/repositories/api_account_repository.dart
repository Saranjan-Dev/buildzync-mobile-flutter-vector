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
      '/owner/account/profile',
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
    return _client.put<UserProfile>(
      '/owner/account/profile',
      data: {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': ?address?.trim(),
        'nicNumber': ?nicNumber?.trim(),
        'profilePhoto': ?profilePhoto,
      },
      parser: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<UserProfile> updateLanguage(String localeCode) {
    return _client.put<UserProfile>(
      '/owner/account/language',
      data: {'preferredLanguage': localeCode},
      parser: (data) => UserProfile.fromJson(data as Map<String, dynamic>),
    );
  }
}
