import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/partner_providers.dart';

const _partnerSlides = [
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_2_dispatch.png',
    titleEn: 'Get Verified Highway Truck Jobs',
    titleHi: 'हाइवे ट्रक रिपेयर जॉब्स सीधे पाएँ',
    subtitleEn: 'Receive loud SOS alerts from stranded trucks around your garage with distance and payout preview.',
    subtitleHi: 'अपने गैराज के आसपास ख़राब ट्रकों के तुरंत सायरन अलर्ट और अनुमानित कमाई देखें।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_1_sos.png',
    titleEn: 'Exact GPS & Highway Direction',
    titleHi: 'सही GPS लोकेशन और हाइवे दिशा',
    subtitleEn: 'Navigate straight to the right carriageway side with free Google Maps turn-by-turn directions.',
    subtitleHi: 'फ़्री Google Maps नेविगेशन से सीधे सही साइड पर ट्रक तक पहुँचें।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_3_quote_otp.png',
    titleEn: '0% Commission on Spare Parts',
    titleHi: 'स्पेयर पार्ट्स पर 0% कमीशन',
    subtitleEn: 'Send itemized parts + labour quotes, verify Start/End OTP, and save 50% with Pro (5% commission).',
    subtitleHi: 'आइटम-वाइज़ कोट भेजें, OTP से काम पूरा करें, और Pro प्लान (5% कमीशन) से ज़्यादा बचाएँ।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_4_fleet_map.png',
    titleEn: 'Grow Earnings Across Corridors',
    titleHi: 'रोज़ाना कमाई और डिजिटल लेजर',
    subtitleEn: 'Track weekly earnings, instant payouts, cash dues, and verified ratings inside one simple app.',
    subtitleHi: 'वीकली कमाई, पेआउट हिस्ट्री, और वेरिफ़ाइड रेटिंग एक ही आसान ऐप में मैनेज करें।',
  ),
];

/// Animated launch splash screen (emblem zoom-in + TT Supermolot Neue wordmark + PARTNER badge).
class PartnerLaunchSplashScreen extends ConsumerWidget {
  const PartnerLaunchSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(partnerLanguageProvider);

    return MarglySplashIntro(
      language: lang,
      badgeLabel: 'PARTNER',
      accentColor: MarglyColors.emeraldDark,
      onComplete: () =>
          ref.read(partnerStageProvider.notifier).state = PartnerStage.onboarding,
    );
  }
}

/// Clean pre-login Permissions screen (Location, Notifications, Mic/Camera & Battery).
class PartnerPermissionsScreen extends ConsumerWidget {
  const PartnerPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(partnerLanguageProvider);

    return MarglyPermissionsScreen(
      language: lang,
      isPartner: true,
      onToggleLanguage: () => ref.read(partnerLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
      onContinue: () =>
          ref.read(partnerStageProvider.notifier).state = PartnerStage.login,
    );
  }
}

class PartnerSplashScreen extends ConsumerWidget {
  const PartnerSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(partnerLanguageProvider);

    return MarglyOnboardingCarousel(
      slides: _partnerSlides,
      language: lang,
      badgeLabel: 'PARTNER',
      accentColor: MarglyColors.emeraldDark,
      onToggleLanguage: () => ref.read(partnerLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
      onFinish: () =>
          ref.read(partnerStageProvider.notifier).state = PartnerStage.permissions,
    );
  }
}

class PartnerLoginScreen extends ConsumerWidget {
  const PartnerLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(partnerLanguageProvider);

    return MarglyAuthScreen(
      language: lang,
      isPartner: true,
      defaultPhone: '',
      defaultShopName: '',
      onToggleLanguage: () => ref.read(partnerLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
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
              final old = ref.read(partnerUserProvider);
              final profile = await MarglySupabase.ensureUserProfile(
                role: UserRole.mechanic,
                name: 'Mechanic Partner',
                phone: normalizedPhone,
                shopName: old.fleetName,
              );
              ref.read(partnerUserProvider.notifier).state = AppUser(
                id: MarglySupabase.currentUser?.id ?? old.id,
                role: UserRole.mechanic,
                name: profile.name,
                phone: normalizedPhone,
                isKycVerified: profile.isKycVerified,
                hasActiveFleetPlan: old.hasActiveFleetPlan,
                fleetName: old.fleetName,
              );
              ref.read(partnerKycVerifiedProvider.notifier).state =
                  profile.isKycVerified;
              final repo = ref.read(partnerRepositoryProvider);
              if (repo is SupabaseMarglyRepository) {
                await repo.refreshSessionData();
              }
              return null;
            }
          : null,
      onAccountCreated: (result) {
        ref.read(partnerUserProvider.notifier).state = AppUser(
          id: MarglySupabase.currentUser?.id ??
              'partner-${result.phone.replaceAll(RegExp(r'\D'), '')}',
          role: UserRole.mechanic,
          name: result.name,
          phone: result.phone,
          isKycVerified: !MarglySupabase.isLive,
          hasActiveFleetPlan: false,
          fleetName: result.shopName,
        );
        ref.read(partnerKycVerifiedProvider.notifier).state =
            !MarglySupabase.isLive;
        if (result.appliedReferralCode != null) {
          ref.read(partnerAppliedReferralProvider.notifier).state =
              result.appliedReferralCode;
        }
        if (result.openHomeDirectly) {
          ref.read(partnerStageProvider.notifier).state = PartnerStage.home;
        }
      },
      onAuthenticated: (phone, shopName) {
        final old = ref.read(partnerUserProvider);
        ref.read(partnerUserProvider.notifier).state = AppUser(
          id: MarglySupabase.currentUser?.id ?? old.id,
          role: old.role,
          name: old.name,
          phone: phone,
          isKycVerified: old.isKycVerified,
          hasActiveFleetPlan: old.hasActiveFleetPlan,
          fleetName: (shopName != null && shopName.isNotEmpty) ? shopName : old.fleetName,
        );
        ref.read(partnerStageProvider.notifier).state = PartnerStage.home;
      },
    );
  }
}
