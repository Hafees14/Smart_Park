import 'package:local_auth/local_auth.dart';
import '../security/secure_storage_service.dart';

/// Optional biometric app-lock layer, on top of (not instead of) JWT auth.
///
/// Even with biometrics enabled, the underlying session is still the
/// secure-storage-held JWT pair. Biometrics here just gate *local app
/// access* (e.g. after backgrounding), they are not used as the actual
/// authentication factor against the backend.
class BiometricService {
  BiometricService._internal();
  static final BiometricService instance = BiometricService._internal();

  final _auth = LocalAuthentication();
  final _storage = SecureStorageService.instance;

  Future<bool> isDeviceSupported() async {
    final supported = await _auth.isDeviceSupported();
    final canCheck = await _auth.canCheckBiometrics;
    return supported && canCheck;
  }

  Future<bool> isEnabled() async {
    final v = await _storage.read(SecureStorageService.kBiometricEnabled);
    return v == 'true';
  }

  Future<void> setEnabled(bool enabled) =>
      _storage.write(SecureStorageService.kBiometricEnabled, enabled.toString());

  Future<bool> authenticate({String reason = 'Authenticate to access SmartPark'}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // allow device PIN/pattern as fallback
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
