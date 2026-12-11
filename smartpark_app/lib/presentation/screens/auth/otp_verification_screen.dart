import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../data/repositories/auth_repository.dart';

/// FR-2: phone OTP verification step after registration.
///
/// SECURITY NOTE: OTP attempts must be rate-limited server-side (e.g.
/// 5 attempts per code, exponential lockout) — never rely on the client
/// to enforce this.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.phone});
  final String phone;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await authRepository.verifyOtp(phone: widget.phone, otp: _otpCtrl.text.trim());
      if (mounted) context.go('/');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your number')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter the 6-digit code sent to ${widget.phone}'),
              const SizedBox(height: 20),
              AppTextField(
                label: 'OTP code',
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                validator: Validators.otp,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              AppButton(label: 'Verify', isLoading: _loading, onPressed: _verify),
              TextButton(
                onPressed: () => authRepository.requestOtp(widget.phone),
                child: const Text('Resend code'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
