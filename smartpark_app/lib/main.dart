import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/providers/auth_provider.dart';

/// SECURITY NOTE on app-lock: consider re-checking biometric auth via
/// BiometricService whenever AppLifecycleState resumes from background,
/// not just at cold start, so a stolen unlocked phone can't simply be
/// reopened into the app. Wire that up in a WidgetsBindingObserver here
/// once the rest of the flow is validated end-to-end.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env is optional in CI/production where --dart-define is used instead.
  }
  runApp(const ProviderScope(child: SmartParkApp()));
}

class SmartParkApp extends ConsumerWidget {
  const SmartParkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'SmartPark',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ),
      routerConfig: router,
    );
  }
}
