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
          userId: user.id,
          roleLabel: 'Driver / Truck Owner',
          isVerified: user.isKycVerified,
          isProOrFleet: user.hasActiveFleetPlan,
          language: lang,
          emergencyContacts: ref.watch(driverEmergencyContactsProvider),
          onEmergencyContactsChanged: (updated) =>
              ref.read(driverEmergencyContactsProvider.notifier).state = updated,
          appliedReferralCode: ref.watch(driverAppliedReferralProvider),
          onReferralCodeApplied: (code) =>
              ref.read(driverAppliedReferralProvider.notifier).state = code,
          onLanguageChanged: (l) => ref.read(driverLanguageProvider.notifier).state = l,
          onNameUpdated: (name) {
            ref.read(driverUserProvider.notifier).state = AppUser(
              id: user.id,
              role: user.role,
              name: name,
              phone: user.phone,
              isKycVerified: user.isKycVerified,
              hasActiveFleetPlan: user.hasActiveFleetPlan,
              fleetName: user.fleetName,
            );
            if (MarglySupabase.isLive) {
              MarglySupabase.updateUserName(name);
            }
          },
          onSubscriptionChanged: (active) =>
              ref.read(driverUserProvider.notifier).state = AppUser(
            id: user.id,
            role: user.role,
            name: user.name,
            phone: user.phone,
            isKycVerified: user.isKycVerified,
            hasActiveFleetPlan: active,
            fleetName: active ? 'Bharat Cargo Logistics' : null,
          ),
          recentWork: ref
              .read(driverRepositoryProvider)
              .getJobHistory()
              .take(4)
              .map(
                (j) => MarglyRecentWorkItem(
                  jobCode: j.jobCode,
                  title: '${j.truckRegistration} • ${j.issue.label(lang == AppLanguage.hi)}',
                  subtitle: j.landmarkText,
                  amountLabel: '₹${j.totalAmount}',
                  statusLabel: j.status.name.toUpperCase(),
                ),
              )
              .toList(),
          onLogout: () async {
            await MarglySupabase.signOut();
            ref.read(driverStageProvider.notifier).state = DriverStage.login;
          },
        ),
    };

    return MarglyDoubleBackExit(
      language: lang,
      onInterceptBack: () {
        final history = ref.read(driverTabHistoryProvider);
        final popped = MarglyTabHistory.pop(history);
        if (popped != null) {
          ref.read(driverTabHistoryProvider.notifier).state = popped.$1;
          ref.read(driverTabIndexProvider.notifier).state = popped.$2;
          return true;
        }
        return false;
      },
      child: Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Image.asset(
          'assets/images/margly_logo_horizontal_white.png',
          height: 30,
          fit: BoxFit.contain,
          semanticLabel: s.t('app_name'),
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
          if (!MarglySupabase.isLive) MockModeBanner(text: s.t('mock_banner')),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: MarglyFloatingPillNavBar(
        currentIndex: tab,
        onTap: (i) {
          final history = ref.read(driverTabHistoryProvider);
          ref.read(driverTabHistoryProvider.notifier).state =
              MarglyTabHistory.push(history, i);
          ref.read(driverTabIndexProvider.notifier).state = i;
        },
        items: [
          MarglyPillNavItem(
            icon: Icons.emergency_outlined,
            selectedIcon: Icons.emergency_rounded,
            label: lang == AppLanguage.hi ? 'SOS सहायता' : 'SOS Help',
            activeColor: MarglyColors.highwayOrange,
          ),
          MarglyPillNavItem(
            icon: Icons.local_shipping_outlined,
            selectedIcon: Icons.local_shipping_rounded,
            label: lang == AppLanguage.hi ? 'मेरे व्हीकल' : 'My Vehicles',
            activeColor: MarglyColors.royalBlue,
          ),
          MarglyPillNavItem(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long_rounded,
            label: lang == AppLanguage.hi ? 'हिस्ट्री' : 'History',
            activeColor: MarglyColors.royalBlue,
          ),
          MarglyPillNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: lang == AppLanguage.hi ? 'प्रोफ़ाइल' : 'Profile',
            activeColor: MarglyColors.royalBlue,
          ),
        ],
      ),
      ),
    );
  }
}
