import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps flutter_secure_storage with sane, hardened defaults.
///
/// SECURITY PRINCIPLE: tokens, refresh tokens, and any PII never touch
/// SharedPreferences / NSUserDefaults (plaintext on disk). They are
/// stored via the platform Keystore (Android) / Keychain (iOS), which
/// are hardware-backed where available.
class SecureStorageService {
  SecureStorageService._internal();
  static final SecureStorageService instance = SecureStorageService._internal();

  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  final _storage = const FlutterSecureStorage(
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );

  // Key names — never log these values, only key names, even in debug.
  static const kAccessToken = 'access_token';
  static const kRefreshToken = 'refresh_token';
  static const kUserRole = 'user_role';
  static const kBiometricEnabled = 'biometric_enabled';

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value, aOptions: _androidOptions, iOptions: _iosOptions);

  Future<String?> read(String key) =>
      _storage.read(key: key, aOptions: _androidOptions, iOptions: _iosOptions);

  Future<void> delete(String key) =>
      _storage.delete(key: key, aOptions: _androidOptions, iOptions: _iosOptions);

  /// Wipes all locally persisted auth material. Call on logout, on
  /// refresh-token failure, and on detecting a role/account mismatch.
  Future<void> clearAll() => _storage.deleteAll(aOptions: _androidOptions, iOptions: _iosOptions);
}
