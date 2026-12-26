import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';
import 'active_job_screen.dart';
import 'sos_home_screen.dart';
import 'trucks_and_history_screens.dart';

class DriverShell extends ConsumerWidget {
  const DriverShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(driverTabIndexProvider);
    final lang = ref.watch(driverLanguageProvider);
    final s = MarglyStrings(lang);
    final activeJobAsync = ref.watch(activeDriverJobProvider);
    final activeJob = activeJobAsync.valueOrNull;

    final user = ref.watch(driverUserProvider);
    final body = switch (tab) {
      0 => activeJob != null
          ? ActiveJobScreen(job: activeJob)
          : const SosHomeScreen(),
      1 => const MyTrucksScreen(),
      2 => const JobHistoryScreen(),
      _ => MarglySettingsProfileScreen(
          userName: user.name,
          phone: user.phone,
          roleLabel: 'Driver / Truck Owner',
          isVerified: user.isKycVerified,
          isProOrFleet: user.hasActiveFleetPlan,
          language: lang,
          onLanguageChanged: (l) => ref.read(driverLanguageProvider.notifier).state = l,
          onNameUpdated: (name) => ref.read(driverUserProvider.notifier).state = AppUser(
            id: user.id,
            role: user.role,
            name: name,
            phone: user.phone,
            isKycVerified: user.isKycVerified,
            hasActiveFleetPlan: user.hasActiveFleetPlan,
            fleetName: user.fleetName,
          ),
          onLogout: () => ref.read(driverStageProvider.notifier).state = DriverStage.splash,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            Image.asset('assets/images/margly_emblem_white.png', height: 28),
            const SizedBox(width: 8),
            Text(
              s.t('app_name'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.t('nhai_helpline'),
            onPressed: () => ExternalLauncher.callNhaiHelpline(),
            icon: const Icon(Icons.phone_in_talk, color: Color(0xFFFCA5A5)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: LanguageTogglePill(
              current: lang,
              onToggle: () => ref.read(driverLanguageProvider.notifier).state =
                  lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          MockModeBanner(text: s.t('mock_banner')),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => ref.read(driverTabIndexProvider.notifier).state = i,
        backgroundColor: Colors.white,
        indicatorColor: MarglyColors.orangeTint,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.sos_outlined),
            selectedIcon: const Icon(Icons.sos, color: MarglyColors.highwayOrange),
            label: lang == AppLanguage.hi ? 'SOS सहायता' : 'SOS Help',
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            selectedIcon: const Icon(Icons.local_shipping, color: MarglyColors.royalBlue),
            label: lang == AppLanguage.hi ? 'मेरे ट्रक' : 'My Trucks',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long, color: MarglyColors.royalBlue),
            label: lang == AppLanguage.hi ? 'हिस्ट्री' : 'History',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person, color: MarglyColors.royalBlue),
            label: lang == AppLanguage.hi ? 'प्रोफ़ाइल' : 'Profile',
          ),
        ],
      ),
    );
  }
}
