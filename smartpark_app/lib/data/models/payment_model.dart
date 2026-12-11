enum PaymentStatus { pending, succeeded, failed, refunded }
enum PaymentMethod { creditCard, debitCard, googlePay, applePay }

/// IMPORTANT: this model NEVER carries raw card numbers, CVV, or full
/// PAN. Card data is tokenized directly by the payment gateway SDK
/// (Stripe/Adyen/local PSP) on-device; the app only ever sees an opaque
/// payment token / paymentIntentId, which is what gets sent to our own
/// backend. This keeps the app out of PCI-DSS SAQ-D scope.
class PaymentModel {
  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.amount,
    required this.commission,
    required this.status,
    required this.method,
  });

  final String id;
  final String bookingId;
  final double amount;
  final double commission;
  final PaymentStatus status;
  final PaymentMethod method;

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: json['id'] as String,
        bookingId: json['bookingId'] as String,
        amount: (json['amount'] as num).toDouble(),
        commission: (json['commission'] as num).toDouble(),
        status: PaymentStatus.values.firstWhere((s) => s.name == json['status']),
        method: PaymentMethod.values.firstWhere((m) => m.name == json['method']),
      );
}
