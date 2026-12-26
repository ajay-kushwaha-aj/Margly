import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/partner_providers.dart';

const _partnerSlides = [
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_2_dispatch.jpg',
    titleEn: 'Get Verified Highway Truck Jobs',
    titleHi: 'हाइवे ट्रक रिपेयर जॉब्स सीधे पाएँ',
    subtitleEn: 'Receive loud SOS alerts from stranded trucks around your garage with distance and payout preview.',
    subtitleHi: 'अपने गैराज के आसपास ख़राब ट्रकों के तुरंत सायरन अलर्ट और अनुमानित कमाई देखें।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_1_sos.jpg',
    titleEn: 'Exact GPS & Highway Direction',
    titleHi: 'सही GPS लोकेशन और हाइवे दिशा',
    subtitleEn: 'Navigate straight to the right carriageway side with free Google Maps turn-by-turn directions.',
    subtitleHi: 'फ़्री Google Maps नेविगेशन से सीधे सही साइड पर ट्रक तक पहुँचें।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_3_quote_otp.jpg',
    titleEn: '0% Commission on Spare Parts',
    titleHi: 'स्पेयर पार्ट्स पर 0% कमीशन',
    subtitleEn: 'Send itemized parts + labour quotes, verify Start/End OTP, and save 50% with Pro (5% commission).',
    subtitleHi: 'आइटम-वाइज़ कोट भेजें, OTP से काम पूरा करें, और Pro प्लान (5% कमीशन) से ज़्यादा बचाएँ।',
  ),
  MarglyOnboardingSlide(
    imageAsset: 'assets/images/onboarding_4_fleet_map.jpg',
    titleEn: 'Grow Earnings Across Corridors',
    titleHi: 'रोज़ाना कमाई और डिजिटल लेजर',
    subtitleEn: 'Track weekly earnings, instant payouts, cash dues, and verified ratings inside one simple app.',
    subtitleHi: 'वीकली कमाई, पेआउट हिस्ट्री, और वेरिफ़ाइड रेटिंग एक ही आसान ऐप में मैनेज करें।',
  ),
];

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
      onFinish: () => ref.read(partnerStageProvider.notifier).state = PartnerStage.login,
    );
  }
}

class PartnerLoginScreen extends ConsumerStatefulWidget {
  const PartnerLoginScreen({super.key});

  @override
  ConsumerState<PartnerLoginScreen> createState() => _PartnerLoginScreenState();
}

class _PartnerLoginScreenState extends ConsumerState<PartnerLoginScreen> {
  final _phoneCtrl = TextEditingController(text: '9811223344');
  final _shopCtrl = TextEditingController(text: 'Sharma Highway Truck Care');
  final _otpCtrl = TextEditingController();
  bool _sent = false;
  bool _dpdpAccepted = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _shopCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(partnerLanguageProvider);
    final s = MarglyStrings(lang);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: MarglyColors.midnightSlate,
        title: Text(s.t('partner_app_name')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang == AppLanguage.hi ? 'मैकेनिक / गैराज लॉगिन' : 'Mechanic / Garage Login',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _shopCtrl,
                      decoration: InputDecoration(
                        labelText: lang == AppLanguage.hi ? 'गैराज / शॉप का नाम' : 'Garage / Shop Name',
                        prefixIcon: const Icon(Icons.storefront_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: InputDecoration(
                        prefixText: '+91  ',
                        labelText: s.t('phone_hint'),
                        counterText: '',
                      ),
                    ),
                    if (_sent) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: 'OTP',
                          helperText: s.t('otp_hint'),
                          counterText: '',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DpdpLoginConsentRow(
                      language: lang,
                      accepted: _dpdpAccepted,
                      onChanged: (v) => setState(() => _dpdpAccepted = v),
                    ),
                    const SizedBox(height: 12),
                    SosPrimaryButton(
                      label: _sent ? s.t('verify_otp') : s.t('send_otp'),
                      icon: _sent ? Icons.verified_user : Icons.sms,
                      color: MarglyColors.emeraldDark,
                      onPressed: !_dpdpAccepted
                          ? null
                          : () {
                              if (!_sent) {
                                setState(() {
                                  _sent = true;
                                  _otpCtrl.text = '123456';
                                });
                              } else if (_otpCtrl.text.trim() == '123456') {
                                ref.read(partnerStageProvider.notifier).state = PartnerStage.home;
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
