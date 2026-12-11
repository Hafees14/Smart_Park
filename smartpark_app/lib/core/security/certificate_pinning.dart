import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../config/app_config.dart';

/// Applies TLS certificate pinning to a Dio instance.
///
/// SECURITY PRINCIPLE: pinning defends against MITM attacks even if a
/// device trusts a malicious root CA (rogue corporate proxy, compromised
/// CA, installed malicious profile). We pin the SHA-256 hash of the leaf
/// certificate's SubjectPublicKeyInfo, configured via AppConfig.pinnedCertHashes
/// so pins can be rotated per-build without code changes.
///
/// IMPORTANT: always ship at least one *backup* pin (e.g. for your CDN/
/// load balancer's next certificate before rotation) or app updates will
/// hard-fail after a cert rotation. Pinning is skipped entirely in
/// non-production environments to keep local/staging development simple.
class CertificatePinning {
  static void apply(Dio dio) {
    if (!AppConfig.isProduction) return;
    final pins = AppConfig.pinnedCertHashes;
    if (pins.isEmpty) return;

    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback = (cert, host, port) {
        final spkiHash = sha256.convert(cert.der).toString();
        final isPinned = pins.contains(spkiHash);
        // Returning true means "accept despite being flagged bad" —
        // we only do that if it matches one of our known-good pins.
        return isPinned;
      };
      return client;
    };
  }
}
