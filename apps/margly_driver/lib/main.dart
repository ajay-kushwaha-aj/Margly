import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import 'screens/driver_shell.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'state/driver_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MarglyDriverApp()));
}

class MarglyDriverApp extends ConsumerWidget {
  const MarglyDriverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(driverStageProvider);
    final lang = ref.watch(driverLanguageProvider);

    return MaterialApp(
      title: lang == AppLanguage.hi ? 'मार्गली — ट्रक SOS' : 'Margly — Highway Truck SOS',
      debugShowCheckedModeBanner: false,
      theme: MarglyTheme.light(),
      home: switch (stage) {
        DriverStage.splash => const DriverSplashScreen(),
        DriverStage.login => const DriverLoginScreen(),
        DriverStage.home => const DriverShell(),
      },
    );
  }
}
