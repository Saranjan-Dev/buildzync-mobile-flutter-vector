import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/session_provider.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/repository_providers.dart';

final accountProfileProvider = FutureProvider<UserProfile>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isAuthenticated) {
    return Future<UserProfile>.value(
      UserProfile.guest(preferredLanguage: session.localeCode),
    );
  }
  return ref.watch(accountRepositoryProvider).getProfile();
});

final class AccountActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? address,
    String? nicNumber,
    String? profilePhoto,
  }) async {
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(accountRepositoryProvider)
          .updateProfile(
            name: name,
            phone: phone,
            address: address,
            nicNumber: nicNumber,
            profilePhoto: profilePhoto,
          );
      ref.read(sessionProvider.notifier).setAuthenticatedUser(updated);
      ref.invalidate(accountProfileProvider);
      state = const AsyncData(null);
      return updated;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateLanguage(String localeCode) async {
    ref.read(sessionProvider.notifier).setLocale(localeCode);
    final session = ref.read(sessionProvider);
    if (session.isAuthenticated) {
      await ref.read(accountRepositoryProvider).updateLanguage(localeCode);
      ref.invalidate(accountProfileProvider);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(accountRepositoryProvider)
          .changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final accountActionsProvider =
    NotifierProvider<AccountActionsNotifier, AsyncValue<void>>(
      AccountActionsNotifier.new,
    );
