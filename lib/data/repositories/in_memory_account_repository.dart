import '../models/user_profile.dart';
import 'account_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [AccountRepository] backed by [InMemoryOwnerStore].
final class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<UserProfile> getProfile() async {
    await _store.delay();
    return _store.ownerProfile;
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? address,
    String? nicNumber,
    String? profilePhoto,
  }) async {
    await _store.delay();
    if (name.trim().isEmpty) {
      throw ArgumentError('Name cannot be empty.');
    }
    _store.ownerProfile = _store.ownerProfile.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      address: address?.trim(),
      nicNumber: nicNumber?.trim(),
      profilePhoto: profilePhoto ?? _store.ownerProfile.profilePhoto,
    );
    return _store.ownerProfile;
  }

  @override
  Future<UserProfile> updateLanguage(String localeCode) async {
    await _store.delay();
    _store.ownerProfile = _store.ownerProfile.copyWith(
      preferredLanguage: localeCode,
    );
    return _store.ownerProfile;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _store.delay();
    if (currentPassword.isEmpty || newPassword.length < 8) {
      throw ArgumentError('Password does not meet security requirements.');
    }
  }
}
