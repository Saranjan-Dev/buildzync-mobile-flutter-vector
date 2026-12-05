import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction for persisting the Owner's selected UI locale (`en`, `ta`, `si`).
abstract interface class LocaleStorage {
  Future<String?> readLocaleCode();
  Future<void> saveLocaleCode(String localeCode);
}

/// Platform-backed storage for the selected UI locale under `'selected_locale'`.
final class SecureLocaleStorage implements LocaleStorage {
  SecureLocaleStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const String selectedLocaleKey = 'selected_locale';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readLocaleCode() async {
    try {
      return await _storage.read(key: selectedLocaleKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveLocaleCode(String localeCode) async {
    try {
      await _storage.write(key: selectedLocaleKey, value: localeCode);
    } catch (_) {
      // Ignore storage errors in headless test environments.
    }
  }
}

final localeStorageProvider = Provider<LocaleStorage>((ref) {
  return SecureLocaleStorage();
});
