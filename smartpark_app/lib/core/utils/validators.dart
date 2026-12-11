/// Client-side validation. This is UX convenience and defense-in-depth
/// ONLY — the backend MUST re-validate everything server-side, since
/// client-side checks can always be bypassed (rooted device, modified
/// APK, direct API calls). Never trust the client.
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
  // E.164-ish phone format.
  static final _phoneRegex = RegExp(r'^\+?[1-9]\d{7,14}$');

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    if (!_phoneRegex.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }

  /// Mirrors the backend's password policy. Keep these two in sync.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 10) return 'Use at least 10 characters';
    final hasUpper = value.contains(RegExp(r'[A-Z]'));
    final hasLower = value.contains(RegExp(r'[a-z]'));
    final hasDigit = value.contains(RegExp(r'[0-9]'));
    final hasSymbol = value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]'));
    if (!(hasUpper && hasLower && hasDigit && hasSymbol)) {
      return 'Include upper, lower, a number, and a symbol';
    }
    return null;
  }

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().length != 6) return 'Enter the 6-digit code';
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) return 'Code must be numeric';
    return null;
  }
}
