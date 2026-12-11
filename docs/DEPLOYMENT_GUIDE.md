# SmartPark — From Source Code to the Google Play Store (Beginner Guide)

This walks through every phase between "I have this Flutter project" and
"real users can install SmartPark from Google Play." Follow the phases in
order — each one blocks the next.

---

## Phase 0 — Things you need before starting

| Item | Why | Cost |
|---|---|---|
| Google account | To create your Play Console account | Free |
| Google Play Developer account | Required to publish anything | **$25 one-time** |
| A computer with Flutter SDK + Android Studio installed | To build the app | Free |
| A **live backend** (NestJS API, PostgreSQL, hosted somewhere reachable over HTTPS) | The app is useless without it — Play reviewers will test real flows | Hosting cost |
| A real domain + SSL certificate for your API | Required for `usesCleartextTraffic="false"` to work at all | ~$10–15/yr domain |
| A **privacy policy** hosted at a public URL | **Mandatory** for any app handling accounts/location/payments | Free (template below) |
| A company/individual identity for Play Console verification | Google now requires identity + sometimes D-U-N-S verification for organizations | Free, takes 1–2 days |

Do not skip the backend. Submitting an app whose API doesn't exist yet will
fail review the moment a tester tries to log in or book a slot.

---

## Phase 1 — Create your Google Play Developer account

1. Go to https://play.google.com/console/signup.
2. Choose **Individual** (simplest, your own name as developer) or
   **Organization** (a registered business name — needs a D-U-N-S number,
   takes longer).
3. Pay the **$25 one-time registration fee**.
4. Complete identity verification (government ID, sometimes a short video).
   This can take **1–3 business days** — start this in parallel with Phase 2.

---

## Phase 2 — Prepare the app for release

### 2.1 Set your real application ID

In `android/app/build.gradle`, set a permanent, unique applicationId — once
published, **this can never be changed**:

```gradle
defaultConfig {
    applicationId "com.yourcompany.smartpark"   // pick this carefully, forever
    minSdkVersion 23                             // Android 6.0+; matches "Android 10+" target in your SRS if you raise it to 29
    targetSdkVersion 34
    versionCode 1        // integer, must increase on every release
    versionName "1.0.0"  // human-readable, shown to users
}
```

### 2.2 Generate your upload keystore

This is the cryptographic key that proves updates really come from you.
**Losing this file means you can never update your app under the same
listing again** — back it up in at least two safe places (password manager
vault + offline encrypted drive), never in git.

```bash
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

You'll be prompted for a password (store password) and your name/org
details. Then fill in `android/key.properties` (copy from
`key.properties.example` already in this project):

```properties
storePassword=<your password>
keyPassword=<your password>
keyAlias=upload
storeFile=/absolute/path/to/upload-keystore.jks
```

### 2.3 Wire signing + obfuscation into `build.gradle`

Add near the top of `android/app/build.gradle`:

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

Inside the `android { ... }` block:

```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}
buildTypes {
    release {
        signingConfig signingConfigs.release
        minifyEnabled true       // enables R8 code shrinking/obfuscation
        shrinkResources true     // strips unused resources
        proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
    }
}
```

This is what actually activates the `proguard-rules.pro` already included in
this project (see `docs/SECURITY.md` §5).

### 2.4 App icon, name, splash screen

- Replace the default icon: use `flutter_launcher_icons` package, or drop
  pre-sized PNGs into `android/app/src/main/res/mipmap-*/ic_launcher.png`.
- App display name is set via `android:label` in `AndroidManifest.xml`
  (already set to "SmartPark" in this scaffold).

### 2.5 Generate your real certificate pins (production only)

Once your backend has a real TLS certificate:

```bash
openssl s_client -connect api.smartpark.example.com:443 -servername api.smartpark.example.com < /dev/null 2>/dev/null | \
  openssl x509 -pubkey -noout | \
  openssl pkey -pubin -outform der | \
  openssl dgst -sha256 -binary | openssl enc -base64
```

Put the result (plus a backup pin for your next planned cert rotation) into
`android/app/src/main/res/xml/network_security_config.xml` (uncomment the
`<pin-set>` block) and into `CERT_PINS` in your build-time config.

### 2.6 Build the release artifact

Google Play requires an **Android App Bundle**, not a raw APK:

```bash
flutter build appbundle --release \
  --dart-define-from-file=config/prod.json
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## Phase 3 — Set up the app in Play Console

1. Play Console → **Create app**. Enter app name ("SmartPark"), default
   language, app/game type, free/paid.
2. **App content** section — you must declare:
   - **Privacy policy URL** (mandatory — host a real one; see template below)
   - **Data safety form**: declare exactly what you collect — for SmartPark
     that's at minimum: name, email, phone, precise location, and payment
     info (even though you never store raw card numbers, "collects" still
     applies because the booking/payment flow processes it via your
     gateway). Under-declaring here is one of the most common rejection /
     suspension causes.
   - **Government apps / Financial features** declaration — since SmartPark
     processes payments, check whether the **Financial Features** policy
     questionnaire applies in your region; you may need to confirm your
     payment gateway is a licensed processor.
   - **Content rating questionnaire** — answer honestly (no violence/etc.,
     it's a utility app) to get your IARC rating.
   - **Target audience** — select 18+/general; a marketplace handling
     payments should not target children.
   - **Ads** — declare "No ads" if true.
   - **Permissions justification** — for `ACCESS_FINE_LOCATION`, you'll need
     to fill out the **Sensitive permissions** declaration form explaining
     it's used for core parking-search functionality, and may need to submit
     a short screen-recording demonstrating the feature.

3. **Store listing**:
   - Short description (80 chars), full description (4000 chars)
   - App icon (512×512 PNG)
   - Feature graphic (1024×500 PNG)
   - At least 2 phone screenshots (real screenshots from your built app —
     take these from an emulator or device running your release build)
4. **App releases** → create a **Testing track first**:
   - **Internal testing** → add your own email as a tester, upload the
     `.aab`, verify install + core flows (signup, search, booking, payment)
     actually work against your real backend.
   - **Closed testing** (12+ testers for 14 days is required for new
     developer accounts before you're allowed to publish to Production —
     Google added this requirement to fight low-quality app spam).
   - Once closed testing requirements are met, promote to **Production**.

---

## Phase 4 — App Signing by Google Play

When you first upload your `.aab`, Google Play offers **Play App Signing**:
Google holds the final signing key that signs what users actually download,
and your `upload-keystore.jks` only signs your *uploads to Google* — so even
if your upload key is later compromised, Google can help you rotate it
without losing your app's identity. **Accept this** (it's the default and
recommended path; opting out is for advanced cases only).

---

## Phase 5 — Submit for review

- Click **Send for review** on your production release.
- First-time apps typically take **a few hours to a few days**. Apps that
  touch payments, location, or "financial features" get extra scrutiny and
  can take longer.
- Common rejection reasons to pre-empt:
  - Privacy policy missing/incomplete vs. actual data collected
  - Permissions requested but not clearly justified in-app (request
    location only when the user taps "Find parking near me", with a clear
    rationale dialog)
  - Login wall with no way for the reviewer to test core features (provide
    a test account/credentials in the **App access** section of Play
    Console)
  - Broken core flow because the backend wasn't actually live/reachable

---

## Phase 6 — After approval

- **Staged rollout**: release to 10–20% of users first, watch crash rates
  (wire up Firebase Crashlytics) before going to 100%.
- **Versioning for updates**: bump `versionCode` (integer, strictly
  increasing) and `versionName` every release; rebuild and upload a new
  `.aab` to the same app listing.
- **Monitor**: Play Console → Android vitals (crash rate, ANR rate) and
  Data safety re-declare if you ever add a new SDK that collects new data
  types (e.g. adding a new analytics tool later).

---

## Minimal privacy policy starting point

You must adapt this to what your backend *actually* does — don't ship a
generic template without reviewing it against your real data flows, and
have a lawyer review it before launch if you're handling payments in your
jurisdiction.

```
SmartPark Privacy Policy (template — customize before publishing)

We collect: name, email, phone number, precise location (to find nearby
parking), vehicle details, and payment confirmation data (we never store
your full card number — payments are processed by [Your Payment Gateway]).

We use this data to: operate bookings, process payments, send notifications
about your bookings, and calculate owner earnings/commissions.

We share data with: our payment processor, push notification provider
(Firebase), and map provider (Google Maps), strictly to operate the
features you use.

Data retention / deletion: [describe how a user can request account
deletion — Google Play now requires an in-app or web path to request
account + data deletion, separate from uninstalling the app].

Contact: [your support email]
```

Google Play **requires** an account-deletion path (in-app and via a web
form) for any app with account creation — set this up before submitting.

---

## Quick checklist before you submit

- [ ] Real backend deployed over HTTPS, not localhost
- [ ] Certificate pins generated against the real production cert
- [ ] `minifyEnabled true`, `shrinkResources true` in release build
- [ ] Upload keystore generated and backed up safely (not in git)
- [ ] Privacy policy live at a public URL, matches actual data use
- [ ] Account-deletion flow available (in-app + web)
- [ ] Data safety form filled out accurately
- [ ] Permissions justified (location, notifications)
- [ ] Test account credentials provided in Play Console's "App access"
- [ ] Internal + closed testing completed
- [ ] Crash reporting wired up before staged rollout
