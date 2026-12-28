import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

const _driverSlides = [
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_1_sos.png',
    titleEn: 'Highway Breakdown? Send SOS in Seconds',
    titleHi: 'हाइवे पर ट्रक ख़राब? सेकंडों में SOS भेजें',
    subtitleEn: 'Pin live GPS location, landmark side, voice note & photo even on weak highway networks.',
    subtitleHi: 'लाइव GPS, लैंडमार्क दिशा, वॉइस नोट और फ़ोटो तुरंत भेजें — धीमे नेटवर्क पर भी।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_2_dispatch.png',
    titleEn: 'Verified Mechanics Reach You Fast',
    titleHi: 'वेरिफ़ाइड मैकेनिक तेज़ी से पहुँचते हैं',
    subtitleEn: 'Smart 15–60 km radius dispatch connects you to Aadhaar & garage-verified partners with live ETA.',
    subtitleHi: 'स्मार्ट 15–60 km रेडियस अलर्ट से आपको कॉल, WhatsApp, रेटिंग और लाइव ETA तुरंत मिलता है।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_3_quote_otp.png',
    titleEn: 'Dual OTP & Transparent Quotes',
    titleHi: 'डबल OTP और पारदर्शी बिलिंग',
    subtitleEn: 'Start & End OTP protect every repair, with itemized parts (0% commission) and labour quotes.',
    subtitleHi: 'Start/End OTP से भरोसेमंद रिपेयर, और स्पेयर पार्ट्स (0% कमीशन) व लेबर का साफ़ कोट।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_4_fleet_map.png',
    titleEn: 'Live Tracking & Fleet Protection',
    titleHi: 'लाइव ट्रैकिंग और फ़्लीट सुरक्षा',
    subtitleEn: 'Share live tracking links, download GST invoices, and get ₹0 emergency surge on Fleet Plans.',
    subtitleHi: 'लाइव लिंक शेयर करें, GST इनवॉइस पाएँ, और फ़्लीट प्लान पर ₹0 इमरजेंसी चार्ज का लाभ उठाएँ।',
  ),
];

/// Animated launch splash screen (emblem zoom-in + TT Supermolot Neue wordmark).
class DriverLaunchSplashScreen extends ConsumerWidget {
  const DriverLaunchSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(driverLanguageProvider);

    return MarglySplashIntro(
      language: lang,
      accentColor: MarglyColors.highwayOrange,
      onComplete: () =>
          ref.read(driverStageProvider.notifier).state = DriverStage.onboarding,
    );
  }
}

/// Clean pre-login Permissions screen (Location, Notifications, Mic & Camera).
class DriverPermissionsScreen extends ConsumerWidget {
  const DriverPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(driverLanguageProvider);

    return MarglyPermissionsScreen(
      language: lang,
      onToggleLanguage: () => ref.read(driverLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
      onContinue: () =>
          ref.read(driverStageProvider.notifier).state = DriverStage.login,
    );
  }
}

class DriverSplashScreen extends ConsumerWidget {
  const DriverSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(driverLanguageProvider);
    final s = MarglyStrings(lang);

    return MarglyOnboardingCarousel(
      slides: _driverSlides,
      language: lang,
      onToggleLanguage: () => ref.read(driverLanguageProvider.notifier).state =
          lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
      onFinish: () =>
          ref.read(driverStageProvider.notifier).state = DriverStage.permissions,
      accentColor: MarglyColors.highwayOrange,
      footerExtra: TextButton.icon(
        onPressed: () => ExternalLauncher.callNhaiHelpline(),
        icon: const Icon(Icons.phone_in_talk, color: Color(0xFF94A3B8), size: 16),
        label: Text(
          '${s.t('nhai_helpline')} (Emergency Helpline)',
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
        ),
      ),
    );
  }
}
