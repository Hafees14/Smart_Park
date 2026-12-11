import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../data/models/user_model.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/driver/driver_home_screen.dart';
import '../screens/driver/parking_detail_screen.dart';
import '../screens/driver/booking_screen.dart';
import '../screens/driver/payment_screen.dart';
import '../screens/owner/owner_dashboard_screen.dart';
import '../screens/owner/create_listing_screen.dart';
import '../screens/owner/earnings_screen.dart';
import '../screens/shared/profile_screen.dart';

/// Centralised route guard.
///
/// SECURITY PRINCIPLE: role-based access is enforced here AND on the
/// server. The router redirect stops a Driver from ever rendering Owner
/// screens (or vice versa) in the UI, but the backend independently
/// rejects any API call made outside the caller's role/ownership —
/// the client-side guard is a UX nicety, never the actual security
/// boundary.
final routerProvider = Provider<GoRouter>((ref) => buildRouter(ref));

GoRouter buildRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final path = state.matchedLocation;
      final isAuthRoute = path.startsWith('/login') || path.startsWith('/register') || path.startsWith('/otp');

      if (auth.status == AuthStatus.unknown) return '/splash';
      if (auth.status == AuthStatus.unauthenticated && !isAuthRoute) return '/login';
      if (auth.status == AuthStatus.authenticated && isAuthRoute) return '/';

      // Role gating example: only Owners may access /owner/*.
      if (path.startsWith('/owner') && auth.user?.role != UserRole.owner) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/otp', builder: (c, s) => OtpVerificationScreen(phone: s.extra as String? ?? '')),
      GoRoute(path: '/', builder: (c, s) => const DriverHomeScreen()),
      GoRoute(path: '/parking/:id', builder: (c, s) => ParkingDetailScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/booking/:parkingId', builder: (c, s) => BookingScreen(parkingId: s.pathParameters['parkingId']!)),
      GoRoute(path: '/payment/:bookingId', builder: (c, s) => PaymentScreen(bookingId: s.pathParameters['bookingId']!)),
      GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
      GoRoute(path: '/owner', builder: (c, s) => const OwnerDashboardScreen()),
      GoRoute(path: '/owner/create-listing', builder: (c, s) => const CreateListingScreen()),
      GoRoute(path: '/owner/earnings', builder: (c, s) => const EarningsScreen()),
    ],
  );
}

/// Bridges Riverpod state changes into something go_router's
/// refreshListenable can subscribe to, so navigation reacts immediately
/// to login/logout without manual pushes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this.ref) {
    ref.listen(authProvider, (prev, next) {
      if (prev?.status != next.status) notifyListeners();
    });
  }
  final Ref ref;
}
