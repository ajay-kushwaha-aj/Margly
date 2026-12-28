import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import 'screens/driver_shell.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'state/driver_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MarglySupabase.initializeFromEnv();
  runApp(const ProviderScope(child: MarglyDriverApp()));
}

class MarglyDriverApp extends ConsumerWidget {
  const MarglyDriverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(driverStageProvider);
    final lang = ref.watch(driverLanguageProvider);

    final Widget screen = switch (stage) {
      DriverStage.splash => const DriverLaunchSplashScreen(key: ValueKey('driver_splash')),
      DriverStage.onboarding => const DriverSplashScreen(key: ValueKey('driver_onboarding')),
      DriverStage.permissions => const DriverPermissionsScreen(key: ValueKey('driver_permissions')),
      DriverStage.login => const DriverLoginScreen(key: ValueKey('driver_login')),
      DriverStage.home => const DriverShell(key: ValueKey('driver_home')),
    };

    return MaterialApp(
      title: lang == AppLanguage.hi ? 'मार्गली — ट्रक SOS' : 'Margly — Highway Truck SOS',
      debugShowCheckedModeBanner: false,
      theme: MarglyTheme.light(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 520),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: screen,
      ),
    );
  }
}
