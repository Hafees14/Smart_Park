import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_endpoints.dart';
import '../models/payment_model.dart';

/// FR-9 / FR-10: payment processing and commission handling.
///
/// SECURITY PRINCIPLE: this repository never accepts a raw card number.
/// The flow is: (1) the payment gateway's own SDK tokenizes card details
/// on-device and returns an opaque token/paymentMethodId, (2) that token
/// is sent here to create a PaymentIntent, (3) the gateway SDK confirms
/// the intent (often with 3-D Secure / biometric step-up) directly with
/// the gateway, not through our backend. Our backend and this client
/// only ever see tokens, never PAN/CVV — keeping the mobile app out of
/// full PCI-DSS card-data scope.
class PaymentRepository {
  PaymentRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createPaymentIntent({
    required String bookingId,
    required String paymentMethodToken,
  }) async {
    final res = await _dio.post(ApiEndpoints.paymentIntent, data: {
      'bookingId': bookingId,
      'paymentMethodToken': paymentMethodToken,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<PaymentModel> confirmPayment(String paymentIntentId) async {
    final res = await _dio.post(ApiEndpoints.paymentConfirm, data: {
      'paymentIntentId': paymentIntentId,
    });
    return PaymentModel.fromJson(res.data as Map<String, dynamic>);
  }
}

final paymentRepository = PaymentRepository(ApiClient.instance.dio);
