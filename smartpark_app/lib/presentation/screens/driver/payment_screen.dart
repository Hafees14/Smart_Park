import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../widgets/app_button.dart';

/// FR-9 / FR-10: payment + commission display.
///
/// SECURITY NOTE: this screen integrates with the payment gateway's own
/// native SDK (e.g. Stripe PaymentSheet, Adyen Drop-in) to collect card
/// details. Those widgets render gateway-hosted UI and return only a
/// tokenized paymentMethodId — raw card data never enters app memory or
/// app logs. Wire the real SDK's `presentPaymentSheet()`-equivalent call
/// where `_collectPaymentToken()` is stubbed below.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _processing = false;
  String? _error;

  Future<String> _collectPaymentToken() async {
    // TODO: replace with real gateway SDK call, e.g.:
    // final result = await Stripe.instance.presentPaymentSheet();
    // return result.paymentMethodId;
    await Future.delayed(const Duration(milliseconds: 400));
    return 'tok_demo_placeholder';
  }

  Future<void> _pay() async {
    setState(() {
      _processing = true;
      _error = null;
    });
    try {
      final token = await _collectPaymentToken();
      final intent = await paymentRepository.createPaymentIntent(
        bookingId: widget.bookingId,
        paymentMethodToken: token,
      );
      await paymentRepository.confirmPayment(intent['id'] as String);
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _error = 'Payment failed. Please try again or use a different method.');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SmartPark never stores your card details — payment is handled by our PCI-compliant payment partner.',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 24),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            const Spacer(),
            AppButton(label: 'Pay now', isLoading: _processing, onPressed: _pay),
          ],
        ),
      ),
    );
  }
}
