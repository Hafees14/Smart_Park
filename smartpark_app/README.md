# SmartPark — Mobile App Scaffold

A Flutter starter scaffold for the SmartPark parking marketplace, structured
around the SRS/UML design (Driver, Owner, Booking, Payment, Review, etc.) with
a security-first foundation. See [`docs/SECURITY.md`](docs/SECURITY.md) for the
full security architecture, and [`docs/DEPLOYMENT_GUIDE.md`](docs/DEPLOYMENT_GUIDE.md)
for a complete, beginner-friendly path to the Google Play Store.

## What's included

```
lib/
  core/
    config/        # env-driven config (no hardcoded secrets)
    constants/      # API endpoint paths
    network/        # Dio client, auth interceptor, redacted logging
    security/       # secure storage, token manager, biometrics, cert pinning
    errors/         # typed exceptions
    utils/          # client-side validators
  data/
    models/         # User, Vehicle, ParkingSpace, Booking, Payment, Review
    repositories/    # one repository per SRS feature area
  presentation/
    providers/      # Riverpod auth/session state
    routes/         # go_router with auth + role guards
    screens/        # auth, driver, owner, shared
    widgets/        # shared UI components
android/             # hardened manifest, network security config, ProGuard
```

## Prerequisites

This project was authored as source files; it has **not** been run through
`flutter pub get` / `flutter build` in this environment (no Flutter SDK
available here). Before you can run it, install:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Android Studio (for the Android SDK + an emulator) and/or Xcode (macOS only,
  for iOS)
- A real backend implementing the endpoints in
  `lib/core/constants/api_endpoints.dart` (this scaffold is frontend-only; see
  the SRS for the NestJS backend this is designed to talk to)

## First-time setup

```bash
flutter create . --platforms=android,ios --org com.yourcompany   # only if android/ios folders are incomplete after copying
flutter pub get
cp .env.example .env     # then fill in your local API URL
flutter run
```

> The `android/` folder included here has the security-relevant files
> (manifest, network security config, ProGuard rules) pre-written, but a full
> `flutter create` will fill in the rest of the Gradle scaffolding it needs to
> compile (gradle wrapper, `build.gradle` files, `MainActivity.kt`, icons,
> etc.) if they're missing. Diff carefully before overwriting — don't let
> `flutter create` clobber the manifest/network-config you already have.

## Wiring up real integrations (TODOs in the code)

- `driver_home_screen.dart` — replace the hardcoded lat/lng with
  `geolocator`'s current position, requested at point of use.
- `create_listing_screen.dart` — replace hardcoded lat/lng with a real map
  picker; replace stubbed image handling with direct-to-storage upload via a
  server-issued pre-signed URL.
- `payment_screen.dart` — replace `_collectPaymentToken()` with your real
  payment gateway SDK call (Stripe `PaymentSheet`, Adyen Drop-in, etc.).
- `app_config.dart` — populate `--dart-define-from-file` for CI builds.
- `network_security_config.xml` — generate and uncomment real certificate pins
  before your first production release.

## Backend

This app expects a NestJS/PostgreSQL backend implementing the endpoints in
`api_endpoints.dart`, following the `BookingManager`, `PriceStrategy`,
`CommissionPolicy`, and Repository classes from the UML design. That backend
is the actual security boundary for booking-overlap validation, buffer
enforcement, and commission calculation — the client only renders what the
server decides.
