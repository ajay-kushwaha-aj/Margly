import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import 'screens/incoming_sos_modal.dart';
import 'screens/partner_auth_screens.dart';
import 'screens/partner_shell.dart';
import 'state/partner_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MarglyPartnerApp()));
}

class MarglyPartnerApp extends ConsumerWidget {
  const MarglyPartnerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(partnerStageProvider);
    final incomingSos = ref.watch(incomingSosProvider);
    final lang = ref.watch(partnerLanguageProvider);

    return MaterialApp(
      title: lang == AppLanguage.hi ? 'मार्गली पार्टनर — मैकेनिक ऐप' : 'Margly Partner — Mechanic App',
      debugShowCheckedModeBanner: false,
      theme: MarglyTheme.light(isPartner: true),
      home: incomingSos != null
          ? Theme(
              data: MarglyTheme.darkUrgent(),
              child: IncomingSosModal(job: incomingSos),
            )
          : switch (stage) {
              PartnerStage.splash => const PartnerSplashScreen(),
              PartnerStage.login => const PartnerLoginScreen(),
              PartnerStage.home => const PartnerShell(),
            },
    );
  }
}
