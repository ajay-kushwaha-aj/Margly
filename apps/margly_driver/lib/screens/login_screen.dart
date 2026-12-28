import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

class DriverLoginScreen extends ConsumerWidget {
  const DriverLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(driverLanguageProvider);

    return MarglyAuthScreen(
      language: lang,
      defaultPhone: '',
      onToggleLanguage: () => ref.read(driverLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
      onSupportTap: () => ExternalLauncher.callNhaiHelpline(),
      onSendOtp: MarglySupabase.isLive
          ? (normalizedPhone) => MarglySupabase.sendPhoneOtp(normalizedPhone)
          : null,
      onVerifyOtp: MarglySupabase.isLive
          ? (normalizedPhone, otp) async {
              final err = await MarglySupabase.verifyPhoneOtp(
                normalizedPhone: normalizedPhone,
                token: otp,
              );
              if (err != null) return err;
              final old = ref.read(driverUserProvider);
              final profile = await MarglySupabase.ensureUserProfile(
                role: old.role,
                name: 'Driver',
                phone: normalizedPhone,
              );
              ref.read(driverUserProvider.notifier).state = AppUser(
                id: MarglySupabase.currentUser?.id ?? old.id,
                role: old.role,
                name: profile.name,
                phone: normalizedPhone,
                isKycVerified: profile.isKycVerified,
                hasActiveFleetPlan: old.hasActiveFleetPlan,
                fleetName: old.fleetName,
              );
              final repo = ref.read(driverRepositoryProvider);
              if (repo is SupabaseMarglyRepository) {
                await repo.refreshSessionData();
                ref.read(driverVehiclesProvider.notifier).state =
                    repo.getVehicles();
              }
              return null;
            }
          : null,
      onAccountCreated: (result) {
        ref.read(driverUserProvider.notifier).state = AppUser(
          id: MarglySupabase.currentUser?.id ??
              'driver-${result.phone.replaceAll(RegExp(r'\D'), '')}',
          role: result.role,
          name: result.name,
          phone: result.phone,
          isKycVerified: !MarglySupabase.isLive,
          hasActiveFleetPlan: false,
        );
        if (result.appliedReferralCode != null) {
          ref.read(driverAppliedReferralProvider.notifier).state =
              result.appliedReferralCode;
        }
        if (result.emergencyContact != null) {
          final existing = ref.read(driverEmergencyContactsProvider);
          final alreadyExists =
              existing.any((c) => c.phone == result.emergencyContact!.phone);
          if (!alreadyExists && existing.length < 5) {
            ref.read(driverEmergencyContactsProvider.notifier).state = [
              result.emergencyContact!,
              ...existing,
            ];
          }
        }
        if (result.openHomeDirectly) {
          ref.read(driverStageProvider.notifier).state = DriverStage.home;
        }
      },
      onAuthenticated: (phone, _) {
        final old = ref.read(driverUserProvider);
        ref.read(driverUserProvider.notifier).state = AppUser(
          id: MarglySupabase.currentUser?.id ?? old.id,
          role: old.role,
          name: old.name,
          phone: phone,
          isKycVerified: old.isKycVerified,
          hasActiveFleetPlan: old.hasActiveFleetPlan,
          fleetName: old.fleetName,
        );
        ref.read(driverStageProvider.notifier).state = DriverStage.home;
      },
    );
  }
}
