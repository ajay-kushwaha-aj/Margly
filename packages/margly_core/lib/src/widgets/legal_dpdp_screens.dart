import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';

enum LegalDocType { terms, privacy, refund, dpdpNotice, grievance }

class LegalSection {
  final String headingEn;
  final String headingHi;
  final String bodyEn;
  final String bodyHi;
  const LegalSection(this.headingEn, this.headingHi, this.bodyEn, this.bodyHi);
}

abstract final class MarglyLegalDocs {
  static String title(LegalDocType type, bool isHi) => switch (type) {
        LegalDocType.terms => isHi ? 'सेवा की शर्तें (Terms & Conditions)' : 'Terms & Conditions',
        LegalDocType.privacy => isHi ? 'गोपनीयता नीति (Privacy Policy)' : 'Privacy Policy',
        LegalDocType.refund => isHi ? 'रद्दीकरण एवं रिफ़ंड नीति' : 'Cancellation & Refund Policy',
        LegalDocType.dpdpNotice => isHi ? 'DPDP Act, 2023 डेटा नोटिस' : 'DPDP Act, 2023 Data Notice',
        LegalDocType.grievance => isHi ? 'शिकायत निवारण अधिकारी' : 'Grievance Redressal Officer',
      };

  static List<LegalSection> sections(LegalDocType type) => switch (type) {
        LegalDocType.terms => const [
            LegalSection(
              '1. Platform Role (IT Act Sec. 79)',
              '1. प्लेटफ़ॉर्म की भूमिका (IT Act धारा 79)',
              'Margly is a digital marketplace intermediary connecting commercial truck drivers and fleet owners with independent, verified roadside mechanics. Mechanics are independent service providers, not Margly employees.',
              'मार्गली एक डिजिटल मार्केटप्लेस मध्यस्थ है जो ट्रक ड्राइवरों व फ़्लीट मालिकों को स्वतंत्र, वेरिफ़ाइड मैकेनिकों से जोड़ता है। मैकेनिक स्वतंत्र सेवा प्रदाता हैं, मार्गली के कर्मचारी नहीं।',
            ),
            LegalSection(
              '2. Transparent Fees, Quotes & Dual OTP',
              '2. पारदर्शी शुल्क, कोट और डबल OTP',
              'Base inspection (₹300), emergency/night surge (₹299 for 22:00–06:00 IST; ₹0 on Fleet Plan), 0% commission on spare parts, and 10% Free / 5% Pro commission on labour + inspection apply. Repair work beyond inspection requires explicit quote approval. Start OTP confirms arrival and End OTP confirms completion.',
              'बेस इंस्पेक्शन (₹300), इमरजेंसी/रात चार्ज (₹299, 22:00–06:00 IST; फ़्लीट प्लान पर ₹0), स्पेयर पार्ट्स पर 0% कमीशन और लेबर + इंस्पेक्शन पर 10% (Pro पर 5%) कमीशन लागू है। इंस्पेक्शन से ऊपर हर काम के लिए कोट अप्रूवल ज़रूरी है।',
            ),
            LegalSection(
              '3. Safety, Anti-Fraud & NHAI 1033',
              '3. सुरक्षा, फ्रॉड रोकथाम और NHAI 1033',
              'Users must be 18+. Fake SOS requests, repeated cancellations, OTP bypassing, or harassment may lead to suspension. Margly is not a police/ambulance service — dial 112 or NHAI 1033 in emergencies.',
              'उपयोगकर्ता की आयु 18+ होनी चाहिए। फ़ेक SOS, बार-बार कैंसिलेशन या दुर्व्यवहार पर खाता सस्पेंड हो सकता है। आपात स्थिति में 112 या NHAI 1033 पर कॉल करें।',
            ),
          ],
        LegalDocType.privacy => const [
            LegalSection(
              '1. Personal Data We Collect',
              '1. हम कौन सा डेटा लेते हैं',
              'We collect only essential data: name, mobile number, vehicle registration, GPS pickup location, highway direction, optional voice notes/photos, and (for mechanics) Aadhaar/shop KYC documents.',
              'हम केवल ज़रूरी डेटा लेते हैं: नाम, मोबाइल नंबर, ट्रक नंबर, GPS लोकेशन, हाइवे दिशा, वैकल्पिक वॉइस नोट/फ़ोटो, और (मैकेनिक के लिए) आधार/गैराज KYC दस्तावेज़।',
            ),
            LegalSection(
              '2. Storage & Security',
              '2. सुरक्षा और स्टोरेज',
              'All traffic is encrypted over HTTPS/TLS. Mechanic KYC documents sit inside private encrypted buckets accessible solely to authorized KYC officers under RBAC. Passwords, raw Aadhaar and OTPs are redacted from logs.',
              'सभी डेटा HTTPS/TLS से सुरक्षित रहता है। KYC दस्तावेज़ प्राइवेट एन्क्रिप्टेड स्टोरेज में रहते हैं जिन्हें केवल अधिकृत KYC अधिकारी ही देख सकते हैं।',
            ),
            LegalSection(
              '3. No Sale of Personal Data',
              '3. डेटा बिक्री पर पूर्ण रोक',
              'Margly never sells your personal phone number or location trail to third-party advertisers or brokers.',
              'मार्गली आपका मोबाइल नंबर या लोकेशन डेटा कभी किसी विज्ञापनदाता या ब्रोकर को नहीं बेचता।',
            ),
          ],
        LegalDocType.refund => const [
            LegalSection(
              '1. Before Mechanic Arrival',
              '1. मैकेनिक पहुँचने से पहले',
              'Drivers may cancel a request free of charge before Start OTP verification. Pre-authorized digital payments are refunded within 5–7 business days.',
              'Start OTP से पहले रिक्वेस्ट बिना किसी शुल्क के रद्द की जा सकती है। ऑनलाइन भुगतान 5–7 कार्यदिवस में रिफ़ंड हो जाता है।',
            ),
            LegalSection(
              '2. After Inspection Arrival',
              '2. इंस्पेक्शन के लिए पहुँचने पर',
              'If a driver rejects the repair quote after the mechanic verifies Start OTP on site, only the agreed base inspection fee (and applicable emergency surge) is payable.',
              'Start OTP के बाद यदि ड्राइवर रिपेयर कोट मना करता है, तो केवल बेस इंस्पेक्शन फ़ीस (और लागू इमरजेंसी चार्ज) देय होगा।',
            ),
            LegalSection(
              '3. Quote Disputes',
              '3. कोट विवाद समाधान',
              'Disputes raised within 48 hours of job completion are reviewed by Margly Support with itemized bill adjustments or partial Razorpay refunds.',
              'काम पूरा होने के 48 घंटों में उठाए गए विवाद की जाँच कर बिल एडजस्टमेंट या आंशिक रिफ़ंड दिया जाता है।',
            ),
          ],
        LegalDocType.dpdpNotice => const [
            LegalSection(
              'Legal Status (DPDP Act, 2023 & Rules, 2025)',
              'कानूनी स्थिति (DPDP Act, 2023 व Rules, 2025)',
              'Draft v1.0 (27 Dec 2026). DPDP Rules, 2025 were notified on 13 Nov 2025: Phase 1 (Board setup, Nov 2025) and Phase 2 (Consent Managers, Nov 2026) are in force; Phase 3 full enforcement (notice, consent, 72-hr breach reporting, rights & penalties) begins 13 May 2027. Margly is aligned as a pre-Phase-3 DPDP-ready draft.',
              'ड्राफ़्ट v1.0 (27 दिसंबर 2026)। DPDP Rules, 2025 (13 नवंबर 2025 को अधिसूचित) के अनुसार फ़ेज़ 1 (बोर्ड गठन) और फ़ेज़ 2 (कंसेंट मैनेजर) लागू हो चुके हैं, जबकि फ़ेज़ 3 (मुख्य नियम, 72-घंटे ब्रीच रिपोर्टिंग व जुर्माना) 13 मई 2027 से लागू होगा। मार्गली फ़िलहाल प्री-फ़ेज़-3 DPDP-रेडी ड्राफ़्ट पर है।',
            ),
            LegalSection(
              'Your Rights as a Data Principal (Sec. 11–14)',
              'डेटा प्रिंसिपल के आपके अधिकार (धारा 11–14)',
              'You hold the right to: (a) access a summary of your personal data, (b) correct inaccurate details, (c) withdraw optional consents anytime, (d) request account erasure, (e) nominate an authorized person (Sec. 14), and (f) raise grievances before escalating to the DPBI (Sec. 13).',
              'आपको अधिकार है: (क) डेटा सारांश देखने का, (ख) गलत डेटा सुधारने का, (ग) वैकल्पिक सहमति वापस लेने का, (घ) खाता/डेटा मिटाने का अनुरोध करने का, (ङ) नामांकन (धारा 14), और (च) शिकायत निवारण (धारा 13)।',
            ),
            LegalSection(
              'Statutory Retention Exception (Sec. 8(7))',
              'कानूनी रिकॉर्ड अपवाद (धारा 8(7))',
              'Upon erasure request, profile and non-statutory media are purged within 30 days. Completed GST tax invoices and immutable audit logs are retained solely as required under Indian tax/cyber law.',
              'डेटा हटाने के अनुरोध पर प्रोफ़ाइल और मीडिया 30 दिनों में हटा दिए जाते हैं। केवल भारतीय टैक्स व साइबर कानून के तहत ज़रूरी GST इनवॉइस और ऑडिट रिकॉर्ड सुरक्षित रखे जाते हैं।',
            ),
          ],
        LegalDocType.grievance => const [
            LegalSection(
              'Data Protection & Grievance Officer (Draft)',
              'डेटा संरक्षण एवं शिकायत निवारण अधिकारी (ड्राफ़्ट)',
              'Officer: [Name — To be confirmed]\nEntity: [Legal Entity Name — To be confirmed]\nEmail: [grievance@margly.in]\nSupport: [support@margly.in]\nNHAI Emergency Helpline: 1033',
              'अधिकारी: [नाम — पुष्टि बाकी]\nसंस्था: [कंपनी का नाम — पुष्टि बाकी]\nईमेल: [grievance@margly.in]\nसपोर्ट: [support@margly.in]\nNHAI आपातकालीन हेल्पलाइन: 1033',
            ),
            LegalSection(
              'Resolution Timeline (Rule 14(3))',
              'शिकायत समाधान समय-सीमा (नियम 14(3))',
              'Target acknowledgement within 48 hours and resolution within 30 days (within the statutory 90-day maximum cap under DPDP Rules, 2025).',
              'लक्ष्य: 48 घंटों में पावती और 30 दिनों के भीतर समाधान (DPDP Rules, 2025 की अधिकतम 90-दिन सीमा के भीतर)।',
            ),
          ],
      };
}

class MarglyLegalDocScreen extends StatelessWidget {
  final LegalDocType docType;
  final AppLanguage language;

  const MarglyLegalDocScreen({
    super.key,
    required this.docType,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final isHi = language == AppLanguage.hi;
    final sections = MarglyLegalDocs.sections(docType);

    return Scaffold(
      appBar: AppBar(title: Text(MarglyLegalDocs.title(docType, isHi))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: MarglyColors.emeraldTint,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: MarglyColors.emeraldDark),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isHi
                              ? 'ड्राफ़्ट v1.0 · दिनांक: 27 दिसंबर 2026 · DPDP Act, 2023 & Rules, 2025'
                              : 'Draft v1.0 · Date: 27 Dec 2026 · DPDP Act, 2023 & Rules, 2025',
                          style: const TextStyle(fontSize: 12.2, fontWeight: FontWeight.w700, color: MarglyColors.emeraldDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...sections.map((sec) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHi ? sec.headingHi : sec.headingEn,
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: MarglyColors.royalBlue),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isHi ? sec.bodyHi : sec.bodyEn,
                              style: const TextStyle(fontSize: 13.8, height: 1.55, color: MarglyColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive Granular Consent & Data Principal Rights Hub (DPDP Act, 2023)
class MarglyDpdpConsentScreen extends StatefulWidget {
  final AppLanguage language;
  final String userName;
  final String maskedPhone;
  final String roleLabel;
  final VoidCallback onRequestAccountDeletion;

  const MarglyDpdpConsentScreen({
    super.key,
    required this.language,
    required this.userName,
    required this.maskedPhone,
    required this.roleLabel,
    required this.onRequestAccountDeletion,
  });

  @override
  State<MarglyDpdpConsentScreen> createState() => _MarglyDpdpConsentScreenState();
}

class _MarglyDpdpConsentScreenState extends State<MarglyDpdpConsentScreen> {
  bool _mediaConsent = true;
  bool _whatsappUpdates = true;
  bool _fleetSharing = true;
  bool _marketingOptIn = false; // Default OFF per DPDP strict opt-in!
  String _lastUpdated = '27 Dec 2026';

  void _touchTimestamp() {
    final now = DateTime.now();
    _lastUpdated = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} IST';
  }

  void _showExportSummary(bool isHi) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isHi ? 'आपका संग्रहीत डेटा सारांश' : 'Your Personal Data Summary'),
        content: SingleChildScrollView(
          child: Text(
            'Name: ${widget.userName}\n'
            'Phone (masked): ${widget.maskedPhone}\n'
            'Role: ${widget.roleLabel}\n'
            'Essential Dispatch & GPS: Granted (Core)\n'
            'Voice/Photo Uploads: ${_mediaConsent ? "Granted" : "Withdrawn"}\n'
            'WhatsApp/SMS Updates: ${_whatsappUpdates ? "Granted" : "Withdrawn"}\n'
            'Fleet Location Sharing: ${_fleetSharing ? "Granted" : "Withdrawn"}\n'
            'Promotional Offers: ${_marketingOptIn ? "Opted-in" : "Off"}\n'
            'Consent Updated: $_lastUpdated\n\n'
            'Note: Raw Aadhaar, OTPs and passwords are never exposed.',
            style: const TextStyle(fontSize: 13, height: 1.5, fontFamily: 'monospace'),
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(isHi ? 'ठीक है' : 'Done')),
        ],
      ),
    );
  }

  void _confirmErasure(bool isHi) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_forever, color: MarglyColors.danger, size: 32),
        title: Text(isHi ? 'खाता व डेटा मिटाने का अनुरोध?' : 'Request Account & Data Erasure?'),
        content: Text(
          isHi
              ? 'आपकी प्रोफ़ाइल और लाइव मीडिया 30 दिनों के भीतर हटा दिए जाएँगे। भारतीय टैक्स कानून के अनुसार पूरे हुए GST इनवॉइस रिकॉर्ड सुरक्षित रहेंगे (DPDP धारा 8(7))।'
              : 'Your profile and uploaded media will be deleted within 30 days. Completed GST invoices are retained only as required by Indian tax law (DPDP Sec. 8(7)).',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isHi ? 'रद्द करें' : 'Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MarglyColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onRequestAccountDeletion();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isHi
                        ? 'डेटा मिटाने का अनुरोध दर्ज कर लिया गया (टिकट: DPDP-2026)।'
                        : 'Erasure request logged (Ticket: DPDP-2026).',
                  ),
                ),
              );
            },
            child: Text(isHi ? 'अनुरोध सबमिट करें' : 'Submit Erasure'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;

    return Scaffold(
      appBar: AppBar(title: Text(isHi ? 'DPDP Act डेटा व सहमति केंद्र' : 'DPDP Act Consent & Privacy')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: MarglyColors.pearlCanvas,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi ? 'अलग-अलग सहमति नियंत्रण (धारा 6)' : 'Granular Consent Controls (Sec. 6)',
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isHi
                            ? 'वैकल्पिक अनुमति कभी भी बंद कर सकते हैं। अपडेट: $_lastUpdated'
                            : 'Withdraw any optional consent anytime. Updated: $_lastUpdated',
                        style: const TextStyle(fontSize: 12.5, color: MarglyColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: true,
                      onChanged: null,
                      title: Text(isHi ? 'आवश्यक GPS और ब्रेकडाउन डिस्पैच' : 'Essential GPS & Breakdown Dispatch', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(isHi ? 'मुख्य सेवा के लिए अनिवार्य' : 'Required for core SOS dispatch'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _mediaConsent,
                      onChanged: (v) => setState(() { _mediaConsent = v; _touchTimestamp(); }),
                      title: Text(isHi ? 'वॉइस नोट और फ़ोटो प्रोसेसिंग' : 'Voice Notes & Damage Photos', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(isHi ? 'केवल रिपेयर डायग्नोसिस हेतु' : 'Used solely for repair diagnosis'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _whatsappUpdates,
                      onChanged: (v) => setState(() { _whatsappUpdates = v; _touchTimestamp(); }),
                      title: Text(isHi ? 'SMS / WhatsApp जॉब अपडेट्स' : 'SMS / WhatsApp Job Updates', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(isHi ? 'OTP, ETA और इनवॉइस अलर्ट' : 'OTP, ETA & invoice alerts'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _fleetSharing,
                      onChanged: (v) => setState(() { _fleetSharing = v; _touchTimestamp(); }),
                      title: Text(isHi ? 'फ़्लीट मालिक को लाइव ट्रैकिंग शेयर' : 'Share Live Location with Fleet Owner', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _marketingOptIn,
                      onChanged: (v) => setState(() { _marketingOptIn = v; _touchTimestamp(); }),
                      title: Text(isHi ? 'प्रमोशनल ऑफ़र्स व नए कॉरिडोर' : 'Promotional Offers & Updates', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(isHi ? 'डिफ़ॉल्ट बंद (Strict Opt-in)' : 'Off by default (strict opt-in)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.download_outlined, color: MarglyColors.royalBlue),
                      title: Text(isHi ? 'मेरा डेटा सारांश देखें / डाउनलोड करें' : 'Access / Export My Data Summary', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('DPDP Act Sec. 11'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showExportSummary(isHi),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.gavel_outlined, color: MarglyColors.royalBlue),
                      title: Text(isHi ? 'DPDP नोटिस पूरा पढ़ें' : 'Read Full DPDP Notice', style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: LegalDocType.dpdpNotice, language: widget.language)),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.support_agent_outlined, color: MarglyColors.royalBlue),
                      title: Text(isHi ? 'शिकायत निवारण अधिकारी (Grievance)' : 'Grievance Redressal Officer', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text('grievance@margly.in • 48h SLA'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: LegalDocType.grievance, language: widget.language)),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_outline, color: MarglyColors.danger),
                      title: Text(
                        isHi ? 'खाता व व्यक्तिगत डेटा मिटाएँ' : 'Request Account & Data Erasure',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: MarglyColors.danger),
                      ),
                      subtitle: const Text('DPDP Act Sec. 12(3)'),
                      trailing: const Icon(Icons.chevron_right, color: MarglyColors.danger),
                      onTap: () => _confirmErasure(isHi),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact DPDP affirmative consent checkbox & links for Driver / Partner Login screens.
class DpdpLoginConsentRow extends StatelessWidget {
  final AppLanguage language;
  final bool accepted;
  final ValueChanged<bool> onChanged;

  const DpdpLoginConsentRow({
    super.key,
    required this.language,
    required this.accepted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isHi = language == AppLanguage.hi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: accepted,
          onChanged: (v) => onChanged(v ?? false),
          title: Text(
            isHi
                ? 'मैं सेवा की शर्तें, गोपनीयता नीति और DPDP Act, 2023 डेटा नोटिस से सहमत हूँ।'
                : 'I agree to the Terms, Privacy Policy, and DPDP Act, 2023 Data Notice.',
            style: const TextStyle(fontSize: 12.2, height: 1.35),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: LegalDocType.terms, language: language)),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(isHi ? 'शर्तें' : 'Terms', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: LegalDocType.privacy, language: language)),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(isHi ? 'गोपनीयता' : 'Privacy', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: LegalDocType.dpdpNotice, language: language)),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('DPDP Act', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }
}
