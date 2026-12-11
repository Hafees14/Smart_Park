# SmartPark Mobile — Security Architecture

This document explains the security decisions baked into this scaffold, mapped to
[OWASP MASVS](https://mas.owasp.org/MASVS/) categories. Treat this as a checklist
to keep satisfied as the app grows — not a one-time setup.

## 1. Authentication & Session (MASVS-AUTH)

- **JWT access + refresh tokens.** Access tokens are short-lived (server should
  issue ~15 min). Refresh tokens are long-lived but the **backend must rotate them
  on every use** (issue a new refresh token and invalidate the old one). This means
  a stolen refresh token only works once before the legitimate user's next refresh
  invalidates it and the server can detect the reuse as a signal of compromise.
- **Single-flight refresh** (`TokenManager`) — concurrent 401s trigger exactly one
  refresh call; this prevents a race where two requests each burn the one-time
  refresh token.
- **Biometric app-lock is a local gate, not an auth factor against the backend.**
  The actual session is still the JWT pair in secure storage. Biometrics just
  decide whether the *device* shows the already-logged-in UI.
- **OTP / password reset endpoints must be rate-limited server-side.** The client
  validates format only; brute-force protection is a backend responsibility.

## 2. Data Storage (MASVS-STORAGE)

- All tokens live in `flutter_secure_storage`, which is backed by the **Android
  Keystore** (`EncryptedSharedPreferences`) and **iOS Keychain** — never
  `SharedPreferences` / `NSUserDefaults`, which are plaintext on a rooted/jailbroken
  device.
- `android:allowBackup="false"` stops app data (including any cached tokens) from
  being swept into `adb backup` or Android Auto Backup to Google Drive.
- No PII or tokens are ever written to log files. Debug logging
  (`RedactedLoggingInterceptor`) redacts passwords/tokens/OTP/card fields and is
  compiled out of release builds entirely via `kDebugMode` gating.
- Password text field controllers are disposed promptly; passwords are never
  cached, never sent to analytics/crash reporting.

## 3. Network Communication (MASVS-NETWORK)

- **No cleartext HTTP, anywhere**, enforced by `network_security_config.xml`
  (`cleartextTrafficPermitted="false"`) — a debug-only override permits
  `localhost`/`10.0.2.2` for local development and is excluded from release builds
  by Android Gradle's `src/debug` vs `src/main` source-set merging.
- **Certificate pinning** (`CertificatePinning`) pins the production API's
  SubjectPublicKeyInfo hash. Always ship a backup pin for your next certificate
  rotation, or app updates will hard-fail post-rotation until you push a new build.
- Explicit, finite timeouts on every request (connect/receive/send) to avoid
  silent hangs masking failures.

## 4. Platform Interaction (MASVS-PLATFORM)

- Runtime permissions (location, notifications) are requested **just-in-time**,
  at the point of use — never pre-emptively at launch. Keep the permission list in
  `AndroidManifest.xml` minimal; Google Play's Data Safety review flags unused or
  overbroad permissions.
- Biometric prompts use `local_auth` with device PIN/pattern fallback
  (`biometricOnly: false`) so users aren't locked out if biometrics fail.

## 5. Code Quality & Build (MASVS-CODE / MASVS-RESILIENCE)

- Release builds must enable **R8/ProGuard** (`minifyEnabled true`,
  `shrinkResources true`) — see `proguard-rules.pro`. Only `-keep` classes that are
  accessed via reflection; never blanket-keep your own app code, or you lose the
  obfuscation benefit.
- Secrets (API base URL, Maps key, cert pins) are injected via `.env` (gitignored)
  for local dev or `--dart-define-from-file` at CI build time for
  staging/production — never hardcoded in source, never committed.
- **Important client-side-secret caveat:** anything compiled into a mobile app
  (including a Google Maps API key) is extractable by a sufficiently motivated
  attacker. Treat client-side keys as *restricted* (scoped to your app's package
  name + SHA-1 signing fingerprint via the Google Cloud Console), never as truly
  secret. Real secrets (DB credentials, payment gateway private keys, JWT signing
  keys) belong only on the backend, never in the mobile binary.

## 6. Payments (PCI-DSS scope reduction)

- The app **never** collects, transmits, or stores a raw card number, CVV, or
  full PAN. Card entry happens inside the payment gateway's own SDK UI
  (Stripe/Adyen/local PSP), which returns only an opaque token. That token — not
  card data — is what `PaymentRepository` sends to the SmartPark backend. This
  keeps the mobile app out of full PCI-DSS card-data scope (SAQ A / SAQ A-EP
  territory rather than SAQ D).

## 7. Authorization (defense in depth, not the boundary)

- The router's role checks (Driver vs Owner vs Admin routes) are a **UX
  convenience only**. The real authorization boundary is the backend rejecting
  any request outside the caller's role/ownership, independent of what the
  (potentially modified) client sends. Never trust client-side role checks alone.

## 8. Recommended ongoing practices

- Run `flutter pub outdated` and review CVEs for dependencies before each release.
- Penetration-test the API (not just the app) before public launch — booking
  overlap logic, commission calculation, and buffer-period enforcement are exactly
  the kind of business logic that needs server-side test coverage, since a client
  bypass attempt is trivial (this is why FR-5/FR-7/FR-8 validation must live in
  `BookingManager` on the server, never solely in `BookingScreen`).
- Consider adding root/jailbreak detection and a basic anti-tamper check before
  handling payments, if your risk profile warrants it — these raise the bar but
  are not a substitute for server-side validation.
