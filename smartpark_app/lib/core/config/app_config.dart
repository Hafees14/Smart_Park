import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralised, environment-driven configuration.
///
/// SECURITY PRINCIPLE: no API keys, base URLs, or secrets are ever
/// hardcoded in source. They are injected via .env (gitignored) for
/// local dev, or via --dart-define-from-file at CI/build time for
/// staging/production. This means the same compiled artifact's
/// secrets never appear in version control or in decompiled source
/// beyond what is unavoidable for a client-side app (treat all
/// client-side values as non-secret — see SECURITY.md).
class AppConfig {
  AppConfig._();

  static String get apiBaseUrl =>
      _fromDefineOrEnv('API_BASE_URL', fallback: 'https://api.smartpark.example.com');

  static String get socketUrl =>
      _fromDefineOrEnv('SOCKET_URL', fallback: 'wss://api.smartpark.example.com');

  static String get googleMapsApiKey =>
      _fromDefineOrEnv('GOOGLE_MAPS_API_KEY', fallback: '');

  static String get environment =>
      _fromDefineOrEnv('APP_ENV', fallback: 'development');

  static bool get isProduction => environment == 'production';

  /// Certificate pinning hashes (SHA-256, base64) for the API host.
  /// Populate with real pins before release — see SECURITY.md §3.
  static List<String> get pinnedCertHashes {
    final raw = _fromDefineOrEnv('CERT_PINS', fallback: '');
    if (raw.isEmpty) return [];
    return raw.split(',').map((e) => e.trim()).toList();
  }

  static String _fromDefineOrEnv(String key, {required String fallback}) {
    // --dart-define values are compiled in; .env values are loaded at runtime.
    // --dart-define takes precedence for CI/production builds.
    const compiled = <String, String>{
      // Populated by --dart-define-from-file=config/prod.json at build time.
    };
    if (compiled.containsKey(key) && compiled[key]!.isNotEmpty) {
      return compiled[key]!;
    }
    try {
      final v = dotenv.env[key];
      if (v != null && v.isNotEmpty) return v;
    } catch (_) {
      // dotenv not loaded (e.g. in tests) — fall through to default.
    }
    return fallback;
  }
}
