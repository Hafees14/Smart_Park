# Keep rules for libraries used by this app. R8/ProGuard minification +
# resource shrinking should be ENABLED for release builds
# (minifyEnabled true, shrinkResources true in build.gradle) so the
# shipped APK/AAB is obfuscated and stripped of unused code/resources —
# this raises the bar for reverse engineering significantly.

# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

# Play Core / deferred components (required if using dynamic feature delivery)
-keep class com.google.android.play.core.** { *; }

# Firebase Messaging
-keep class com.google.firebase.messaging.** { *; }

# Gson/JSON model classes used via reflection, if any are added later:
# -keep class com.example.smartpark_app.models.** { *; }

# Do NOT blanket -keep your own app's classes — that defeats the point
# of obfuscation. Only add -keep rules for classes accessed via
# reflection (e.g. JSON deserialization without code-gen).
