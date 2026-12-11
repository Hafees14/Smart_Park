import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/security/token_manager.dart';
import '../../core/errors/app_exceptions.dart';
import '../models/user_model.dart';

/// FR-1 / FR-2: registration, login, OTP, OAuth.
///
/// SECURITY PRINCIPLE: this is the ONLY layer allowed to touch raw
/// credentials. Passwords are sent over TLS directly to the backend and
/// are never persisted on-device in any form (not even briefly) beyond
/// the lifetime of the form fields used to collect them.
class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<UserModel> login({required String email, required String password}) async {
    try {
      final res = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });
      await _persistSession(res.data);
      return UserModel.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    try {
      await _dio.post(ApiEndpoints.register, data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role.name,
      });
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> requestOtp(String phone) async {
    try {
      await _dio.post(ApiEndpoints.requestOtp, data: {'phone': phone});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<UserModel> verifyOtp({required String phone, required String otp}) async {
    try {
      final res = await _dio.post(ApiEndpoints.verifyOtp, data: {'phone': phone, 'otp': otp});
      await _persistSession(res.data);
      return UserModel.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Best-effort server-side invalidation; always clear local state.
    } finally {
      await TokenManager.instance.clearSession();
    }
  }

  Future<void> _persistSession(Map<String, dynamic> data) async {
    await TokenManager.instance.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
  }

  AppException _mapError(DioException e) {
    if (e.response?.statusCode == 401) return UnauthorizedException();
    if (e.response?.statusCode == 422 || e.response?.statusCode == 400) {
      final errors = (e.response?.data?['errors'] as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ) ??
          <String, String>{};
      return ValidationException(
        e.response?.data?['message']?.toString() ?? 'Invalid input',
        fieldErrors: errors,
      );
    }
    if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout) {
      return NetworkUnavailableException();
    }
    return ServerException();
  }
}

final authRepository = AuthRepository(ApiClient.instance.dio);
