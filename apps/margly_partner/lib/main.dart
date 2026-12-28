import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import 'screens/incoming_sos_modal.dart';
import 'screens/job_cancelled_alert_modal.dart';
import 'screens/partner_auth_screens.dart';
import 'screens/partner_shell.dart';
import 'state/partner_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MarglySupabase.initializeFromEnv();
  runApp(const ProviderScope(child: MarglyPartnerApp()));
}

class MarglyPartnerApp extends ConsumerWidget {
  const MarglyPartnerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(partnerStageProvider);
    final incomingSos = ref.watch(incomingSosProvider);
    final cancelledAlert = ref.watch(cancelledJobAlertProvider);
    final lang = ref.watch(partnerLanguageProvider);

    final Widget stageScreen = switch (stage) {
      PartnerStage.splash =>
        const PartnerLaunchSplashScreen(key: ValueKey('partner_splash')),
      PartnerStage.onboarding =>
        const PartnerSplashScreen(key: ValueKey('partner_onboarding')),
      PartnerStage.permissions =>
        const PartnerPermissionsScreen(key: ValueKey('partner_permissions')),
      PartnerStage.login =>
        const PartnerLoginScreen(key: ValueKey('partner_login')),
      PartnerStage.home =>
        const PartnerShell(key: ValueKey('partner_home')),
    };

    return MaterialApp(
      title: lang == AppLanguage.hi ? 'मार्गली पार्टनर — मैकेनिक ऐप' : 'Margly Partner — Mechanic App',
      debugShowCheckedModeBanner: false,
      theme: MarglyTheme.light(isPartner: true),
      home: cancelledAlert != null
          ? Theme(
              data: MarglyTheme.darkUrgent(),
              child: JobCancelledAlertModal(event: cancelledAlert),
            )
          : (incomingSos != null
              ? Theme(
                  data: MarglyTheme.darkUrgent(),
                  child: IncomingSosModal(job: incomingSos),
                )
              : AnimatedSwitcher(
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
                  child: stageScreen,
                )),
    );
  }
}
