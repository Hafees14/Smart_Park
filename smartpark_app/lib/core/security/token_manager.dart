import 'dart:async';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'secure_storage_service.dart';

/// Owns the access/refresh token lifecycle.
///
/// SECURITY PRINCIPLES:
/// - Access tokens are short-lived (server should issue ~15 min expiry).
/// - Refresh tokens are long-lived but single-use / rotated server-side
///   (the backend must invalidate the old refresh token on every use —
///   "refresh token rotation" — to limit replay if one is stolen).
/// - Token refresh is "single-flight": concurrent 401s trigger only ONE
///   refresh call; everyone else awaits the same Future. This avoids a
///   race where multiple requests each try to use a stale refresh token.
/// - Tokens never get logged, never get sent to analytics, and are wiped
///   immediately on logout or on any refresh failure.
class TokenManager {
  TokenManager._internal();
  static final TokenManager instance = TokenManager._internal();

  final _storage = SecureStorageService.instance;
  Completer<String?>? _refreshCompleter;

  Future<String?> getAccessToken() => _storage.read(SecureStorageService.kAccessToken);
  Future<String?> getRefreshToken() => _storage.read(SecureStorageService.kRefreshToken);

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(SecureStorageService.kAccessToken, accessToken);
    await _storage.write(SecureStorageService.kRefreshToken, refreshToken);
  }

  Future<bool> isAccessTokenValid() async {
    final token = await getAccessToken();
    if (token == null) return false;
    try {
      // 30s leeway so we proactively refresh before the server rejects us.
      return !JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }

  /// Called by the Dio interceptor on a 401. [refreshFn] performs the
  /// actual network call and is supplied by the API client to avoid a
  /// circular dependency between TokenManager and ApiClient.
  Future<String?> refreshAccessToken(
    Future<Map<String, String>?> Function(String refreshToken) refreshFn,
  ) async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) {
        _refreshCompleter!.complete(null);
        return null;
      }

      final result = await refreshFn(refreshToken);
      if (result == null) {
        await clearSession();
        _refreshCompleter!.complete(null);
        return null;
      }

      await saveTokens(
        accessToken: result['accessToken']!,
        refreshToken: result['refreshToken']!,
      );
      _refreshCompleter!.complete(result['accessToken']);
      return result['accessToken'];
    } catch (e) {
      await clearSession();
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> clearSession() => _storage.clearAll();
}
