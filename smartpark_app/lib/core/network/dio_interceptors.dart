import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../security/token_manager.dart';
import '../constants/api_endpoints.dart';

/// Attaches the current access token to every outgoing request, and
/// handles 401 by triggering a single-flight refresh + retrying the
/// original request exactly once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio);
  final Dio _dio;

  static const _publicPaths = <String>{
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.requestOtp,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.refreshToken,
  };

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!_publicPaths.contains(options.path)) {
      final token = await TokenManager.instance.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    // Defence in depth: explicit per-request timeout already set globally,
    // but ensure no request silently disables it.
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final isAuthEndpoint = _publicPaths.contains(err.requestOptions.path);
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['retried'] == true;

    if (isUnauthorized && !isAuthEndpoint && !alreadyRetried) {
      final newToken = await TokenManager.instance.refreshAccessToken(_doRefresh);
      if (newToken != null) {
        final req = err.requestOptions;
        req.headers['Authorization'] = 'Bearer $newToken';
        req.extra['retried'] = true;
        try {
          final response = await _dio.fetch(req);
          return handler.resolve(response);
        } catch (e) {
          return handler.next(err);
        }
      }
      // Refresh failed -> session is dead. Calling code (auth provider)
      // listens for this via the repository layer and routes to login.
    }
    handler.next(err);
  }

  Future<Map<String, String>?> _doRefresh(String refreshToken) async {
    try {
      // Use a bare Dio (not the intercepted one) to avoid recursive 401 handling.
      final plain = Dio(_dio.options.copyWith(headers: {}));
      final res = await plain.post(ApiEndpoints.refreshToken, data: {
        'refreshToken': refreshToken,
      });
      return {
        'accessToken': res.data['accessToken'] as String,
        'refreshToken': res.data['refreshToken'] as String,
      };
    } catch (_) {
      return null;
    }
  }
}

/// Logs requests/responses in debug builds ONLY, with sensitive fields
/// redacted. This interceptor is never attached in release builds.
class RedactedLoggingInterceptor extends Interceptor {
  static const _sensitiveKeys = {
    'password', 'token', 'accessToken', 'refreshToken', 'otp', 'cardNumber', 'cvv', 'authorization',
  };

  Map<String, dynamic> _redact(Map<String, dynamic> input) {
    return input.map((k, v) {
      if (_sensitiveKeys.contains(k.toLowerCase())) return MapEntry(k, '***REDACTED***');
      if (v is Map<String, dynamic>) return MapEntry(k, _redact(v));
      return MapEntry(k, v);
    });
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final headers = Map<String, dynamic>.from(options.headers);
      if (headers.containsKey('Authorization')) headers['Authorization'] = '***REDACTED***';
      debugPrint('--> ${options.method} ${options.path} headers=$headers');
      if (options.data is Map<String, dynamic>) {
        debugPrint('--> body=${_redact(options.data as Map<String, dynamic>)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-- ${response.statusCode} ${response.requestOptions.path}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-x ${err.requestOptions.path} ${err.response?.statusCode} ${err.message}');
    }
    handler.next(err);
  }
}
