/// REST endpoint paths, grouped by SRS functional requirement.
/// Keeping these centralised avoids typo-based bugs and makes it easy
/// to audit exactly what the client talks to.
class ApiEndpoints {
  ApiEndpoints._();

  // FR-1 / FR-2: Auth
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const refreshToken = '/auth/refresh';
  static const logout = '/auth/logout';
  static const requestOtp = '/auth/otp/request';
  static const verifyOtp = '/auth/otp/verify';
  static const oauthGoogle = '/auth/oauth/google';
  static const oauthApple = '/auth/oauth/apple';

  // FR-3 / FR-4: Parking
  static const parkingSpaces = '/parking-spaces';
  static String parkingSpaceById(String id) => '/parking-spaces/$id';
  static const parkingSearch = '/parking-spaces/search';

  // FR-5 / FR-6 / FR-7 / FR-8: Booking
  static const bookings = '/bookings';
  static String bookingById(String id) => '/bookings/$id';
  static String bookingExtend(String id) => '/bookings/$id/extend';
  static String bookingBuffer(String id) => '/bookings/$id/buffer';

  // FR-9 / FR-10: Payments
  static const paymentIntent = '/payments/intent';
  static const paymentConfirm = '/payments/confirm';

  // FR-11: Reviews
  static String reviews(String bookingId) => '/bookings/$bookingId/reviews';

  // FR-13 / FR-14: Earnings
  static const earnings = '/owners/earnings';
  static const withdrawals = '/owners/withdrawals';

  // FR-12: Notifications
  static const registerDeviceToken = '/notifications/device-token';
}
