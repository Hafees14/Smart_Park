import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../security/certificate_pinning.dart';
import 'dio_interceptors.dart';

/// Single shared Dio instance for the whole app.
///
/// SECURITY PRINCIPLES applied here:
/// - HTTPS-only base URL (enforced again at the OS level via
///   network_security_config.xml / ATS so HTTP cannot be used even if
///   a URL is ever misconfigured).
/// - Sane, explicit timeouts (prevents resource exhaustion / hangs from
///   masking failures).
/// - Certificate pinning applied in production builds only.
/// - Verbose request/response logging is compiled out of release builds
///   entirely (kDebugMode-gated), so it cannot leak in a shipped APK.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        contentType: 'application/json',
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    CertificatePinning.apply(_dio);

    _dio.interceptors.add(AuthInterceptor(_dio));
    if (kDebugMode) {
      _dio.interceptors.add(RedactedLoggingInterceptor());
    }
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Dio get dio => _dio;
}
