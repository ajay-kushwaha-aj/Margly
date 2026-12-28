import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../services/external_launcher.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

class MarglyTutorialItem {
  final String id;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;
  final String categoryEn;
  final String categoryHi;
  final String durationLabel;
  final IconData icon;
  final Color accentColor;
  final List<String> stepsEn;
  final List<String> stepsHi;

  /// Optional external video URL (YouTube / MP4) to wire up later when real videos are uploaded.
  final String? videoUrl;

  const MarglyTutorialItem({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
    required this.categoryEn,
    required this.categoryHi,
    required this.durationLabel,
    required this.icon,
    required this.accentColor,
    required this.stepsEn,
    required this.stepsHi,
    this.videoUrl,
  });
}

abstract final class MarglyTutorialCatalog {
  static const List<MarglyTutorialItem> driverTutorials = [
    MarglyTutorialItem(
      id: 'drv_sos',
      titleEn: 'How to send a highway SOS',
      titleHi: 'हाइवे पर SOS मदद कैसे मँगाएँ?',
      subtitleEn: 'Pick your problem icon and call the nearest mechanic in 10 seconds.',
      subtitleHi: 'सिर्फ़ फ़ोटो/आइकन चुनकर 10 सेकंड में नज़दीकी मैकेनिक बुलाएँ।',
      categoryEn: 'Basics',
      categoryHi: 'शुरुआत',
      durationLabel: '1:30',
      icon: Icons.sos_rounded,
      accentColor: MarglyColors.highwayOrange,
      stepsEn: [
        'On Home screen, tap the icon matching your truck problem (e.g. Tyre, Brake, Battery).',
        'Select your truck size (6W / 10W / 12W / 14W) and highway side.',
        'Tap the big orange "Find Nearest Mechanic" button.',
      ],
      stepsHi: [
        'होम स्क्रीन पर अपनी ट्रक समस्या का सही आइकन दबाएँ (जैसे टायर, ब्रेक, बैटरी)।',
        'अपने ट्रक का प्रकार (6W / 10W / 12W / 14W) और हाइवे साइड चुनें।',
        'नीचे बड़ा नारंगी "नज़दीकी मैकेनिक खोजें" बटन दबाएँ।',
      ],
    ),
    MarglyTutorialItem(
      id: 'drv_media',
      titleEn: 'Send voice note & photo',
      titleHi: 'आवाज़ (Voice) और फ़ोटो कैसे भेजें?',
      subtitleEn: 'No need to type — just speak your problem and click a photo.',
      subtitleHi: 'लिखने की ज़रूरत नहीं — बोलकर समस्या बताएँ और फ़ोटो भेजें।',
      categoryEn: 'Easy help',
      categoryHi: 'आसान मदद',
      durationLabel: '1:05',
      icon: Icons.mic_rounded,
      accentColor: MarglyColors.royalBlue,
      stepsEn: [
        'Tap the "Voice Note" button and speak what happened in Hindi or your language.',
        'Tap "Add Photo" to take a clear photo of the broken part or tyre.',
        'Both work smoothly even on slow 2G highway internet.',
      ],
      stepsHi: [
        '"आवाज़ बोलें" बटन दबाएँ और अपनी भाषा में समस्या बताएँ।',
        '"फ़ोटो लें" दबाकर ख़राब हिस्से या टायर की साफ़ फ़ोटो खींचें।',
        'धीमे हाइवे नेटवर्क पर भी आवाज़ व फ़ोटो आसानी से पहुँच जाते हैं।',
      ],
    ),
    MarglyTutorialItem(
      id: 'drv_otp_bill',
      titleEn: 'Dual OTP & checking your bill',
      titleHi: 'OTP सुरक्षा और बिल कैसे चेक करें?',
      subtitleEn: 'Safe Start/End OTP and 0% commission on spare parts.',
      subtitleHi: 'Start/End OTP से सुरक्षित काम और स्पेयर पार्ट्स पर 0% कमीशन।',
      categoryEn: 'Safety & bill',
      categoryHi: 'सुरक्षा व बिल',
      durationLabel: '1:50',
      icon: Icons.verified_user_rounded,
      accentColor: MarglyColors.emeraldDark,
      stepsEn: [
        'Give Start OTP only when the mechanic reaches your truck.',
        'Check parts & labour estimate on screen before approving work.',
        'Give End OTP only after your truck repair is fully done.',
      ],
      stepsHi: [
        'Start OTP तभी दें जब मैकेनिक आपके ट्रक के पास पहुँच जाए।',
        'काम शुरू करने से पहले स्क्रीन पर पार्ट्स और लेबर का बिल देखकर अप्रूव करें।',
        'काम पूरा होने के बाद ही End OTP मैकेनिक को बताएँ।',
      ],
    ),
    MarglyTutorialItem(
      id: 'drv_track',
      titleEn: 'Live tracking & NHAI 1033',
      titleHi: 'लाइव लोकेशन और 1033 हेल्पलाइन',
      subtitleEn: 'Share your live repair status with fleet owner or family.',
      subtitleHi: 'मालिक या परिवार के साथ लाइव ट्रैकिंग लिंक तुरंत शेयर करें।',
      categoryEn: 'Tracking',
      categoryHi: 'ट्रैकिंग',
      durationLabel: '1:20',
      icon: Icons.share_location_rounded,
      accentColor: Color(0xFF0284C7),
      stepsEn: [
        'After a mechanic accepts, tap "Share Live Link" on the job screen.',
        'Send the link via WhatsApp so the owner can track ETA & bill.',
        'In any highway emergency, tap the red phone icon to dial 1033.',
      ],
      stepsHi: [
        'मैकेनिक मिलने पर स्क्रीन पर "लाइव लिंक शेयर करें" दबाएँ।',
        'WhatsApp पर लिंक भेजकर मालिक को लोकेशन व बिल दिखाएँ।',
        'किसी भी हाइवे इमरजेंसी में ऊपर लाल फ़ोन आइकन से 1033 पर कॉल करें।',
      ],
    ),
  ];

  static const List<MarglyTutorialItem> partnerTutorials = [
    MarglyTutorialItem(
      id: 'prt_duty',
      titleEn: 'Turn Duty ON/OFF',
      titleHi: 'ड्यूटी चालू और बंद कैसे करें?',
      subtitleEn: 'Stay ONLINE to get nearby truck breakdown alerts with loud siren.',
      subtitleHi: 'नज़दीकी ट्रक ब्रेकडाउन अलर्ट पाने के लिए ड्यूटी चालू रखें।',
      categoryEn: 'Basics',
      categoryHi: 'शुरुआत',
      durationLabel: '1:15',
      icon: Icons.power_settings_new_rounded,
      accentColor: MarglyColors.emeraldDark,
      stepsEn: [
        'Open the Duty tab and toggle the big top switch to ONLINE.',
        'Keep phone battery set to "Unrestricted" so night SOS sirens ring loudly.',
        'Toggle OFFLINE anytime your workshop is closed.',
      ],
      stepsHi: [
        'होम (Duty) टैब में ऊपर बड़ा बटन दबाकर ड्यूटी चालू (ONLINE) करें।',
        'फ़ोन बैटरी सेटिंग "Unrestricted" रखें ताकि रात में सायरन तुरंत बजे।',
        'दुकान बंद होने पर कभी भी ड्यूटी बंद (OFFLINE) कर सकते हैं।',
      ],
    ),
    MarglyTutorialItem(
      id: 'prt_accept',
      titleEn: 'Accept SOS & open Google Maps',
      titleHi: 'नया SOS सायरन और रास्ता देखना',
      subtitleEn: 'Check distance, truck issue & payout before accepting within 45s.',
      subtitleHi: 'दूरी, खराबी और कमाई देखकर 45 सेकंड में जॉब ACCEPT करें।',
      categoryEn: 'Jobs',
      categoryHi: 'जॉब्स',
      durationLabel: '1:40',
      icon: Icons.navigation_rounded,
      accentColor: MarglyColors.highwayOrange,
      stepsEn: [
        'Read the truck issue, distance and estimated payout on the red siren alert.',
        'Tap "ACCEPT JOB" to lock the breakdown request.',
        'Tap "Open Maps" to navigate straight to the right side of the highway.',
      ],
      stepsHi: [
        'लाल सायरन स्क्रीन पर खराबी, दूरी और अनुमानित कमाई देखें।',
        'काम लेने के लिए "जॉब ACCEPT करें" बटन दबाएँ।',
        'सीधे सही हाइवे साइड पर पहुँचने के लिए "मैप खोलें" दबाएँ।',
      ],
    ),
    MarglyTutorialItem(
      id: 'prt_quote',
      titleEn: 'Verify OTP & send quote',
      titleHi: 'OTP डालना और बिल/कोट भेजना',
      subtitleEn: 'Separate parts (0% comm.) and labour cleanly in seconds.',
      subtitleHi: 'पार्ट्स (0% कमीशन) और लेबर का अलग-अलग बिल भेजें।',
      categoryEn: 'Billing',
      categoryHi: 'बिलिंग',
      durationLabel: '2:05',
      icon: Icons.receipt_long_rounded,
      accentColor: MarglyColors.royalBlue,
      stepsEn: [
        'Ask the driver for the 4-digit Start OTP after arriving.',
        'Add spare parts and labour charges clearly and send the quote.',
        'After repair, enter End OTP to complete the job and receive payment.',
      ],
      stepsHi: [
        'पहुँचने के बाद ड्राइवर से 4-अंकों का Start OTP लेकर डालें।',
        'स्पेयर पार्ट्स और लेबर चार्ज साफ़-साफ़ जोड़कर कोट भेजें।',
        'काम पूरा होने पर End OTP डालकर काम समाप्त करें।',
      ],
    ),
    MarglyTutorialItem(
      id: 'prt_earnings',
      titleEn: 'Track earnings & save with Pro',
      titleHi: 'कमाई देखना और Pro से बचत',
      subtitleEn: 'View daily payouts, settle cash commission & save 50% with Pro.',
      subtitleHi: 'रोज़ की कमाई, बकाया कमीशन और Pro प्लान (5% कमीशन) समझें।',
      categoryEn: 'Earnings',
      categoryHi: 'कमाई',
      durationLabel: '1:35',
      icon: Icons.account_balance_wallet_rounded,
      accentColor: Color(0xFFD97706),
      stepsEn: [
        'Open the Earnings tab to see today & 7-day net payouts.',
        'Clear cash commission dues anytime via UPI.',
        'Switch to Pro (₹399/mo) for 5% commission and wider 45 km alerts.',
      ],
      stepsHi: [
        'कमाई (Earnings) टैब में आज और पिछले 7 दिन की कुल कमाई देखें।',
        'नकद कमीशन बकाया कभी भी UPI से एक क्लिक में जमा करें।',
        'Pro प्लान (₹399/माह) से कमीशन आधा (5%) और 45 km दायरा पाएँ।',
      ],
    ),
  ];
}

/// Dedicated Tutorials & Video Guides screen accessible from the top of Profile.
/// Ready to accept real video URLs ([MarglyTutorialItem.videoUrl]) while giving
/// drivers and mechanics crystal-clear visual step-by-step instructions right now.
class MarglyTutorialsScreen extends StatelessWidget {
  final AppLanguage language;
  final bool isPartner;
  final List<MarglyTutorialItem>? items;

  const MarglyTutorialsScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.items,
  });

  void _openTutorial(BuildContext context, MarglyTutorialItem item, bool isHi) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (ctx) => _TutorialDetailSheet(item: item, isHi: isHi),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = language == AppLanguage.hi;
    final list = items ??
        (isPartner
            ? MarglyTutorialCatalog.partnerTutorials
            : MarglyTutorialCatalog.driverTutorials);

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue,
        title: Text(
          isHi ? 'ट्यूटोरियल और वीडियो गाइड' : 'Tutorials & Video Guides',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: [
              // Intro Header Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.play_circle_filled_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi ? 'ऐप चलाना सीखें — बिल्कुल आसान!' : 'Learn the app step by step',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHi
                                ? 'छोटे वीडियो और आसान स्टेप्स से हर फ़ीचर समझें।'
                                : 'Quick video slots and clear visual guides for every feature.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12.8,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Tutorial Cards
              ...list.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: MarglyPressScale(
                      pressedScale: 0.975,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openTutorial(context, item, isHi),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: MarglyColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Clean Video Thumbnail Slot
                                Container(
                                  height: 118,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: MarglyColors.midnightSlate,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        MarglyColors.midnightSlate,
                                        item.accentColor.withValues(alpha: 0.42),
                                      ],
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        right: -18,
                                        bottom: -18,
                                        child: Icon(
                                          item.icon,
                                          size: 110,
                                          color: Colors.white.withValues(alpha: 0.08),
                                        ),
                                      ),
                                      Center(
                                        child: Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.25),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.play_arrow_rounded,
                                            color: item.accentColor,
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 10,
                                        left: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.5),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            isHi ? item.categoryHi : item.categoryEn,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 10,
                                        right: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.65),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.videocam_outlined,
                                                color: Colors.white,
                                                size: 13,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.durationLabel,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Title & Short Subtitle
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isHi ? item.titleHi : item.titleEn,
                                              style: const TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w800,
                                                color: MarglyColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              isHi ? item.subtitleHi : item.subtitleEn,
                                              style: const TextStyle(
                                                fontSize: 12.8,
                                                color: MarglyColors.textSecondary,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: MarglyColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )),

              const SizedBox(height: 6),
              // Quick Help Strip
              MarglyPressScale(
                pressedScale: 0.98,
                child: Material(
                  color: MarglyColors.dangerTint,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => ExternalLauncher.callNhaiHelpline(),
                    leading: const Icon(Icons.phone_in_talk_rounded, color: MarglyColors.danger),
                    title: Text(
                      isHi ? 'फिर भी मदद चाहिए? 1033 पर कॉल करें' : 'Need urgent help? Call 1033',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: MarglyColors.danger,
                      ),
                    ),
                    trailing: const Icon(Icons.call_rounded, color: MarglyColors.danger),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TutorialDetailSheet extends StatelessWidget {
  final MarglyTutorialItem item;
  final bool isHi;

  const _TutorialDetailSheet({required this.item, required this.isHi});

  @override
  Widget build(BuildContext context) {
    final steps = isHi ? item.stepsHi : item.stepsEn;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) => ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            isHi ? item.titleHi : item.titleEn,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: MarglyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Video Player Slot (Ready for real YouTube/MP4 URLs)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: MarglyColors.midnightSlate,
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    MarglyColors.midnightSlate,
                    item.accentColor.withValues(alpha: 0.5),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.videoUrl != null
                        ? (isHi ? 'वीडियो चलाने के लिए टैप करें' : 'Tap to play tutorial video')
                        : (isHi
                            ? 'वीडियो ट्यूटोरियल स्लॉट (${item.durationLabel}) — जल्द जोड़ा जाएगा'
                            : 'Video tutorial slot (${item.durationLabel}) — ready for upload'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            isHi ? 'आसान स्टेप्स:' : 'Simple steps:',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: MarglyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          ...steps.asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: item.accentColor.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: TextStyle(
                            color: item.accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 14.2,
                            color: MarglyColors.textPrimary,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )),

          const SizedBox(height: 14),
          SosPrimaryButton(
            label: isHi ? 'समझ आ गया' : 'Got it',
            icon: Icons.check_circle_outline_rounded,
            color: item.accentColor,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
