import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../services/external_launcher.dart';
import '../services/ticket_store.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';
import 'faq_screen.dart';
import 'tickets_screen.dart';

/// Lightweight recent work item displayed inside Contact Us so users can attach
/// a specific SOS request or repair job directly when chatting or calling support.
class MarglyRecentWorkItem {
  final String jobCode;
  final String title;
  final String subtitle;
  final String amountLabel;
  final String statusLabel;

  const MarglyRecentWorkItem({
    required this.jobCode,
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.statusLabel,
  });
}

class _FaqEntry {
  final String qHi;
  final String qEn;
  final String aHi;
  final String aEn;

  const _FaqEntry({
    required this.qHi,
    required this.qEn,
    required this.aHi,
    required this.aEn,
  });
}

const List<_FaqEntry> _driverFaqs = [
  _FaqEntry(
    qHi: 'मैकेनिक आने में देर हो रही है, क्या करूँ?',
    qEn: 'Mechanic is delayed — what should I do?',
    aHi: 'लाइव मैप से मैकेनिक की दूरी देखें और सीधे Call या WhatsApp करें। अगर 10 मिनट तक कोई जवाब न मिले, तो ऊपर "कस्टमर केयर कॉल" बटन दबाएँ — हम तुरंत दूसरा मैकेनिक भेजेंगे।',
    aEn: 'Check live distance on the map and tap Call or WhatsApp. If there is no response for 10 minutes, call our executive above and we will assign another nearby mechanic.',
  ),
  _FaqEntry(
    qHi: 'Start OTP और End OTP कब देना चाहिए?',
    qEn: 'When should I share Start OTP and End OTP?',
    aHi: 'Start OTP तभी दें जब मैकेनिक आपके ट्रक के पास पहुँच जाए। End OTP तभी दें जब रिपेयर पूरा हो जाए और आप ट्रक जाँच लें।',
    aEn: 'Share Start OTP only when the mechanic physically arrives at your truck. Share End OTP only after the repair is completed and checked.',
  ),
  _FaqEntry(
    qHi: 'क्या स्पेयर पार्ट्स पर कमीशन लगता है?',
    qEn: 'Is there any commission on spare parts?',
    aHi: 'नहीं। स्पेयर पार्ट्स पर Margly का 0% कमीशन है। आप केवल असली पार्ट्स की कीमत और मंजूर किए गए लेबर चार्ज का भुगतान करते हैं।',
    aEn: 'No. Margly charges 0% commission on spare parts. You only pay the actual parts price and your approved labour charge.',
  ),
  _FaqEntry(
    qHi: 'बिल में ज़्यादा पैसे माँगे जाएँ तो क्या करें?',
    qEn: 'What if someone asks for more than the approved quote?',
    aHi: 'कोई अतिरिक्त नकद भुगतान न करें। नीचे अपने हाल के 4 कामों में से उस जॉब को चुनें और चैट या कॉल से शिकायत दर्ज करें — हमारी टीम तुरंत जाँच करेगी।',
    aEn: 'Do not pay extra outside the app quote. Select that job from your 4 recent jobs below and tap Chat or Call to report it immediately.',
  ),
  _FaqEntry(
    qHi: 'इमरजेंसी / रात का ₹299 चार्ज कब लगता है?',
    qEn: 'When does the ₹299 emergency / night charge apply?',
    aHi: 'यह चार्ज रात 10:00 PM से सुबह 6:00 AM के बीच या तेज़ प्रायोरिटी SOS पर लगता है। Margly फ़्लीट प्लान (₹199/ट्रक/माह) पर यह चार्ज हमेशा ₹0 रहता है।',
    aEn: 'It applies between 22:00–06:00 IST or when priority SOS is chosen. On Margly Fleet Plan (₹199/truck/mo), it is always ₹0.',
  ),
  _FaqEntry(
    qHi: 'A4 PDF GST इनवॉइस कैसे डाउनलोड करें?',
    qEn: 'How do I download the A4 PDF GST invoice?',
    aHi: 'नीचे "हिस्ट्री" टैब खोलें → किसी भी जॉब पर "View GST Invoice" दबाएँ → "A4 GST PDF डाउनलोड करें" पर टैप करें।',
    aEn: 'Open the History tab → tap "View GST Invoice" on any job → tap "Download A4 GST PDF".',
  ),
  _FaqEntry(
    qHi: 'कैंसिलेशन और रिफ़ंड नियम क्या हैं?',
    qEn: 'What is the cancellation and refund policy?',
    aHi: 'Start OTP से पहले कैंसिल करने पर कोई चार्ज नहीं लगता और ऑनलाइन भुगतान 5–7 कार्यदिवस में लौट जाता है। Start OTP के बाद रिपेयर मना करने पर केवल बेस इंस्पेक्शन चार्ज लागू होता है।',
    aEn: 'Cancellation before Start OTP is free with refunds in 5–7 business days. After Start OTP arrival, only the agreed base inspection fee applies if you decline repair.',
  ),
  _FaqEntry(
    qHi: 'मेरा ऑनलाइन पेमेंट कट गया लेकिन अपडेट नहीं हुआ?',
    qEn: 'Payment deducted online but job status not updated?',
    aHi: 'घबराएँ नहीं। 5 मिनट इंतज़ार करें या नीचे उस जॉब को चुनकर "चैट करें" पर क्लिक करें — हमारी बिलिंग टीम तुरंत वेरिफ़ाई करेगी।',
    aEn: 'Do not worry. Wait 5 minutes or select that job below and tap Chat with us so our billing team can verify and update the receipt.',
  ),
];

const List<_FaqEntry> _partnerFaqs = [
  _FaqEntry(
    qHi: 'नया SOS सायरन लॉक स्क्रीन पर नहीं बज रहा है?',
    qEn: 'SOS siren is not ringing on locked screen?',
    aHi: 'फ़ोन सेटिंग्स में Margly Partner की बैटरी "Unrestricted" करें, Notification और Alarm Volume चालू रखें, और Profile → Settings में "सायरन वाइब्रेशन" ऑन रखें।',
    aEn: 'Set Margly Partner battery usage to "Unrestricted", keep Notifications and Alarm Volume ON, and enable Siren Vibration in Profile → Settings.',
  ),
  _FaqEntry(
    qHi: 'मेरा कमीशन कितना कटता है?',
    qEn: 'How much commission does Margly charge?',
    aHi: 'स्पेयर पार्ट्स पर 0% कमीशन है। फ़्री प्लान पर लेबर + इंस्पेक्शन पर 10%, और Margly Pro (₹399/माह) पर सिर्फ़ 5% कमीशन कटता है।',
    aEn: '0% commission on spare parts. 10% on labour + inspection on Free plan, and only 5% on Margly Pro (₹399/mo).',
  ),
  _FaqEntry(
    qHi: 'कैश कमीशन बकाया ₹1,000 से ऊपर होने पर क्या होगा?',
    qEn: 'What happens if cash commission due crosses ₹1,000?',
    aHi: 'नए SOS अलर्ट अस्थायी रूप से रुक सकते हैं। Earnings टैब में "Pay UPI now" दबाकर बकाया जमा करते ही अलर्ट तुरंत चालू हो जाते हैं।',
    aEn: 'Incoming SOS alerts may pause temporarily. Settle dues via "Pay UPI now" inside the Earnings tab to resume alerts immediately.',
  ),
  _FaqEntry(
    qHi: 'ड्राइवर लोकेशन पर न मिले या फ़ोन बंद हो तो?',
    qEn: 'Driver is unreachable or not at the pinned spot?',
    aHi: 'पहले कॉल व WhatsApp करके लोकेशन कन्फ़र्म करें। फिर नीचे उस हाल के काम को चुनें और कस्टमर केयर से संपर्क करें ताकि कैंसिलेशन/इंस्पेक्शन रिकॉर्ड सुरक्षित रहे।',
    aEn: 'Try calling and messaging on WhatsApp first. Then pick that recent job below and contact Support so your trip record stays protected.',
  ),
  _FaqEntry(
    qHi: 'KYC वेरिफ़िकेशन कितने समय में पूरा होता है?',
    qEn: 'How long does KYC verification take?',
    aHi: 'आमतौर पर 24 घंटे के भीतर। अगर 24 घंटे से ज़्यादा हो गए हों तो ऊपर "चैट करें" या "कस्टमर केयर कॉल" से अपनी शॉप का नाम बताकर जाँच कराएँ।',
    aEn: 'Usually within 24 hours. If pending longer, tap Chat or Call Executive above with your garage name for fast review.',
  ),
  _FaqEntry(
    qHi: 'Pro प्लान (₹399/माह) के क्या फ़ायदे हैं?',
    qEn: 'What benefits come with Margly Pro (₹399/mo)?',
    aHi: 'आधा कमीशन (5%), ड्राइवर ऐप पर Verified PRO बैज, 45 km प्रायोरिटी Wave-1 अलर्ट, और मासिक GST व कमाई समरी।',
    aEn: 'Half commission (5%), Verified PRO badge on Driver app, 45 km priority Wave-1 alerts, and monthly GST/earnings summaries.',
  ),
  _FaqEntry(
    qHi: 'ड्राइवर कोट अप्रूव न करे तो क्या मिलेगा?',
    qEn: 'What if a driver rejects my quote after arrival?',
    aHi: 'Start OTP वेरिफ़ाई होने के बाद यदि ड्राइवर काम मना करे, तो आपको बेस इंस्पेक्शन चार्ज (₹300 + लागू इमरजेंसी चार्ज) मिलता है।',
    aEn: 'After Start OTP arrival verification, you still receive the base inspection fee (₹300 + applicable emergency surge).',
  ),
];

/// Help Center & Contact Us screen accessible from Profile.
/// Features Chat & Call Executive at top, last 4 recent jobs with direct complaint
/// linking, and a comprehensive searchable/expandable FAQ list.
class MarglyContactUsScreen extends StatefulWidget {
  final AppLanguage language;
  final bool isPartner;
  final List<MarglyRecentWorkItem> recentWork;
  final String supportPhone;

  const MarglyContactUsScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.recentWork = const [],
    this.supportPhone = '+917510066167',
  });

  @override
  State<MarglyContactUsScreen> createState() => _MarglyContactUsScreenState();
}

class _MarglyContactUsScreenState extends State<MarglyContactUsScreen> {
  void _openChatSheet({MarglyRecentWorkItem? job, String? prefillIssue}) {
    final store = MarglyTicketStore.forApp(isPartner: widget.isPartner);
    final isHi = widget.language == AppLanguage.hi;
    SupportTicket? initialTicket;
    if (job != null) {
      final issuePart = prefillIssue != null ? ' — $prefillIssue' : '';
      final initialMsg = isHi
          ? 'जॉब ${job.jobCode} (${job.title})$issuePart के बारे में मदद चाहिए।'
          : 'Need help with job ${job.jobCode} (${job.title})$issuePart.';
      initialTicket = store.createTicket(
        isGrievance: prefillIssue != null,
        category: prefillIssue ?? (isHi ? 'जॉब सहायता' : 'Job Support'),
        subject: '${job.jobCode} • ${prefillIssue ?? job.title}',
        initialMessage: initialMsg,
        linkedJobCode: job.jobCode,
        isHi: isHi,
      );
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (ctx) => _SupportChatSheet(
        isHi: isHi,
        supportPhone: widget.supportPhone,
        store: store,
        job: job,
        prefillIssue: prefillIssue,
        initialTicket: initialTicket,
      ),
    );
  }

  void _openJobHelpSheet(MarglyRecentWorkItem job, bool isHi) {
    final reasons = widget.isPartner
        ? (isHi
            ? const ['पेमेंट / कमीशन समस्या', 'ड्राइवर से संपर्क नहीं', 'गलत लोकेशन / दूरी', 'अन्य समस्या']
            : const ['Payment / commission issue', 'Driver unreachable', 'Wrong location / distance', 'Other issue'])
        : (isHi
            ? const ['ज़्यादा बिल / कोट विवाद', 'मैकेनिक देर से आया', 'रिपेयर में समस्या', 'GST इनवॉइस दिक्कत']
            : const ['Billing / quote dispute', 'Mechanic arrived late', 'Repair quality issue', 'GST invoice issue']);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${job.jobCode} • ${job.title}',
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: MarglyColors.royalBlue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${job.subtitle} · ${job.amountLabel}',
              style: const TextStyle(fontSize: 12.5, color: MarglyColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Text(
              isHi ? 'क्या समस्या है? चुनें:' : 'Select your issue:',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: reasons
                  .map(
                    (r) => ActionChip(
                      label: Text(r, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      backgroundColor: MarglyColors.pearlCanvas,
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openChatSheet(job: job, prefillIssue: r);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openChatSheet(job: job);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MarglyColors.royalBlue,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                      label: Text(isHi ? 'चैट करें' : 'Chat'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ExternalLauncher.callPhone(widget.supportPhone);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MarglyColors.emeraldDark,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: Text(isHi ? 'कॉल करें' : 'Call'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final faqs = widget.isPartner ? _partnerFaqs : _driverFaqs;
    final recentFour = widget.recentWork.take(4).toList();
    final headerBg = widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: headerBg,
        title: Text(
          isHi ? 'संपर्क करें और सहायता' : 'Contact Us & Help',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              // 1. TOP: Chat with Us & Talk to Customer Executive
              Row(
                children: [
                  Expanded(
                    child: _TopSupportCard(
                      icon: Icons.chat_bubble_rounded,
                      color: MarglyColors.royalBlue,
                      title: isHi ? 'चैट करें' : 'Chat with us',
                      subtitle: isHi ? 'तुरंत ऑनलाइन मदद' : 'Instant chat support',
                      onTap: () => _openChatSheet(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TopSupportCard(
                      icon: Icons.support_agent_rounded,
                      color: MarglyColors.emeraldDark,
                      title: isHi ? 'कॉल करें' : 'Talk to executive',
                      subtitle: isHi ? 'कस्टमर केयर से बात' : 'Direct phone call',
                      onTap: () => ExternalLauncher.callPhone(widget.supportPhone),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Live Tickets & Grievance Tracker Entry Card
              ValueListenableBuilder<List<SupportTicket>>(
                valueListenable:
                    MarglyTicketStore.forApp(isPartner: widget.isPartner),
                builder: (context, allTickets, _) {
                  final openCount = allTickets
                      .where((t) => t.status == TicketStatus.open)
                      .length;
                  final closedCount = allTickets
                      .where((t) => t.status == TicketStatus.closed)
                      .length;
                  return MarglyPressScale(
                    pressedScale: 0.98,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MarglyColors.royalBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.confirmation_number_outlined,
                            color: MarglyColors.royalBlue,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          isHi
                              ? 'मेरे टिकट और ग्रीवांस'
                              : 'My tickets & grievances',
                          style: const TextStyle(
                            fontSize: 14.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          isHi
                              ? '$openCount सक्रिय · $closedCount बंद'
                              : '$openCount open · $closedCount closed',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MarglyTicketsScreen(
                              language: widget.language,
                              isPartner: widget.isPartner,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // 2. RECENT 4 WORK / SOS REQUESTS (Tap any to raise complaint/query via Chat or Call!)
              Text(
                widget.isPartner
                    ? (isHi ? 'हाल के 4 काम (शिकायत / जानकारी के लिए चुनें)' : 'Recent 4 jobs (tap for help)')
                    : (isHi ? 'हाल के 4 SOS / रिपेयर काम' : 'Recent 4 SOS / repair requests'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: MarglyColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isHi
                    ? 'किसी काम से जुड़ी समस्या, बिल या शिकायत के लिए उस पर टैप करें।'
                    : 'Tap any recent request to share its ID directly via Chat or Call.',
                style: const TextStyle(fontSize: 12.2, color: MarglyColors.textMuted),
              ),
              const SizedBox(height: 12),

              if (recentFour.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isHi ? 'अभी कोई हालिया काम उपलब्ध नहीं है।' : 'No recent jobs available yet.',
                    style: const TextStyle(color: MarglyColors.textMuted, fontSize: 13),
                  ),
                )
              else
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: recentFour.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => _openJobHelpSheet(item, isHi),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: MarglyColors.royalBlue.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      widget.isPartner
                                          ? Icons.build_outlined
                                          : Icons.local_shipping_outlined,
                                      size: 19,
                                      color: MarglyColors.royalBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              item.jobCode,
                                              style: const TextStyle(
                                                fontSize: 12.2,
                                                fontWeight: FontWeight.w800,
                                                color: MarglyColors.royalBlue,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: MarglyColors.emeraldTint,
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                item.statusLabel,
                                                style: const TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: MarglyColors.emeraldDark,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.8,
                                            fontWeight: FontWeight.w700,
                                            color: MarglyColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          item.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.8,
                                            color: MarglyColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        item.amountLabel,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: MarglyColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: MarglyColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (idx < recentFour.length - 1)
                            const Divider(height: 1, indent: 66, color: Color(0xFFEDF0F5)),
                        ],
                      );
                    }).toList(),
                  ),
                ),

              const SizedBox(height: 26),

              // 3. COMPREHENSIVE FAQ ANSWERS
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isHi ? 'अक्सर पूछे जाने वाले सवाल (FAQ)' : 'Frequently Asked Questions',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MarglyFaqScreen(
                          language: widget.language,
                          isPartner: widget.isPartner,
                        ),
                      ),
                    ),
                    child: Text(
                      isHi ? 'सभी देखें (${MarglyFaqCatalog.all.length}) →' : 'View all (${MarglyFaqCatalog.all.length}) →',
                      style: const TextStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: faqs.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final f = entry.value;
                    return Column(
                      children: [
                        ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          shape: const Border(),
                          collapsedShape: const Border(),
                          title: Text(
                            isHi ? f.qHi : f.qEn,
                            style: const TextStyle(
                              fontSize: 13.6,
                              fontWeight: FontWeight.w700,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                isHi ? f.aHi : f.aEn,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: MarglyColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (idx < faqs.length - 1)
                          const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFEDF0F5)),
                      ],
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Emergency NHAI 1033 Strip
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
                      isHi ? 'हाइवे आपातकालीन सहायता — NHAI 1033' : 'Highway Emergency — NHAI 1033',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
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

class _TopSupportCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TopSupportCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.96,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SupportChatSheet extends StatefulWidget {
  final bool isHi;
  final String supportPhone;
  final MarglyTicketStore store;
  final MarglyRecentWorkItem? job;
  final String? prefillIssue;
  final SupportTicket? initialTicket;

  const _SupportChatSheet({
    required this.isHi,
    required this.supportPhone,
    required this.store,
    this.job,
    this.prefillIssue,
    this.initialTicket,
  });

  @override
  State<_SupportChatSheet> createState() => _SupportChatSheetState();
}

class _SupportChatSheetState extends State<_SupportChatSheet> {
  final _msgCtrl = TextEditingController();
  SupportTicket? _activeTicket;
  final List<_ChatBubble> _messages = [];

  @override
  void initState() {
    super.initState();
    final isHi = widget.isHi;
    _activeTicket = widget.initialTicket;
    _messages.add(
      _ChatBubble(
        fromUser: false,
        text: isHi
            ? 'नमस्ते! Margly सहायता डेस्क में आपका स्वागत है। बताइए हम आपकी क्या मदद कर सकते हैं?'
            : 'Hello! Welcome to Margly Support. How can we help you today?',
      ),
    );
    if (widget.job != null && _activeTicket != null) {
      final j = widget.job!;
      final issuePart = widget.prefillIssue != null ? ' — ${widget.prefillIssue}' : '';
      final initialMsg = isHi
          ? 'जॉब ${j.jobCode} (${j.title})$issuePart के बारे में मदद चाहिए।'
          : 'Need help with job ${j.jobCode} (${j.title})$issuePart.';
      _messages.add(_ChatBubble(fromUser: true, text: initialMsg));
      _messages.add(
        _ChatBubble(
          fromUser: false,
          text: isHi
              ? 'आपका सक्रिय टिकट ${_activeTicket!.ticketNumber} बन गया है और ${j.jobCode} जुड़ा हुआ है। समाधान होने पर ऊपर से टिकट बंद कर सकते हैं।'
              : 'Active ticket ${_activeTicket!.ticketNumber} created with ${j.jobCode} attached. You can close it above once resolved.',
        ),
      );
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    if (_activeTicket != null && !_activeTicket!.isOpen) return;
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final isHi = widget.isHi;
    setState(() {
      if (_activeTicket == null) {
        _activeTicket = widget.store.createTicket(
          isGrievance: false,
          category: isHi ? 'हेल्प और सपोर्ट' : 'Help & Support',
          subject: text.length > 42 ? '${text.substring(0, 42)}...' : text,
          initialMessage: text,
          isHi: isHi,
        );
        _messages.add(_ChatBubble(fromUser: true, text: text));
        _messages.add(
          _ChatBubble(
            fromUser: false,
            text: isHi
                ? 'आपका सक्रिय टिकट ${_activeTicket!.ticketNumber} बन गया है! हमारी टीम जल्द जवाब देगी।'
                : 'Active ticket ${_activeTicket!.ticketNumber} created! Our support team will reply shortly.',
          ),
        );
      } else {
        widget.store.addMessage(_activeTicket!.ticketNumber, text, isHi: isHi);
        _activeTicket = widget.store.findByNumber(_activeTicket!.ticketNumber);
        _messages.add(_ChatBubble(fromUser: true, text: text));
        _messages.add(
          _ChatBubble(
            fromUser: false,
            text: isHi
                ? 'आपका संदेश टिकट ${_activeTicket!.ticketNumber} में जोड़ दिया गया है।'
                : 'Added to active ticket ${_activeTicket!.ticketNumber}.',
          ),
        );
      }
    });
    _msgCtrl.clear();
  }

  void _closeActiveTicket() {
    final t = _activeTicket;
    if (t == null || !t.isOpen) return;
    final isHi = widget.isHi;
    widget.store.closeTicket(t.ticketNumber, isHi: isHi);
    setState(() {
      _activeTicket = widget.store.findByNumber(t.ticketNumber);
      _messages.add(
        _ChatBubble(
          fromUser: false,
          text: isHi
              ? '✅ टिकट ${t.ticketNumber} हल होकर बंद कर दिया गया है।'
              : '✅ Ticket ${t.ticketNumber} has been resolved and closed.',
        ),
      );
    });
  }

  void _openWhatsAppSupport() {
    final jobText = widget.job != null ? 'Job ${widget.job!.jobCode} (${widget.job!.title}): ' : '';
    final issueText = widget.prefillIssue ?? 'Support inquiry';
    ExternalLauncher.openWhatsApp(
      phone: widget.supportPhone,
      message: 'Margly Support — $jobText$issueText',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: MarglyColors.royalBlue,
                    child: Icon(Icons.support_agent_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHi ? 'Margly सपोर्ट चैट' : 'Margly Support Chat',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          _activeTicket != null
                              ? '${_activeTicket!.ticketNumber} • ${_activeTicket!.isOpen ? (isHi ? "सक्रिय" : "OPEN") : (isHi ? "बंद" : "CLOSED")}${widget.job != null ? " • ${widget.job!.jobCode} ${isHi ? 'जुड़ा हुआ है' : 'attached'}" : ""}'
                              : (widget.job != null
                                  ? '${widget.job!.jobCode} ${isHi ? 'जुड़ा हुआ है' : 'attached'}'
                                  : (isHi ? 'ऑनलाइन • तुरंत सहायता' : 'Online • Ready to help')),
                          style: TextStyle(
                            fontSize: 11.2,
                            color: _activeTicket != null && !_activeTicket!.isOpen
                                ? MarglyColors.textMuted
                                : MarglyColors.emeraldDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_activeTicket != null && _activeTicket!.isOpen)
                    TextButton(
                      onPressed: _closeActiveTicket,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                      ),
                      child: Text(
                        isHi ? 'बंद करें' : 'Close',
                        style: const TextStyle(
                          color: MarglyColors.emeraldDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: _openWhatsAppSupport,
                    icon: const MarglyWhatsAppIcon(size: 16, color: Color(0xFF16A34A)),
                    label: const Text('WhatsApp', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
                  final msg = _messages[i];
                  return Align(
                    alignment: msg.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                      constraints: const BoxConstraints(maxWidth: 290),
                      decoration: BoxDecoration(
                        color: msg.fromUser ? MarglyColors.royalBlue : MarglyColors.pearlCanvas,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          fontSize: 13.2,
                          height: 1.4,
                          color: msg.fromUser ? Colors.white : MarglyColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            if (_activeTicket != null && !_activeTicket!.isOpen)
              Container(
                width: double.infinity,
                color: const Color(0xFFF0FDF4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_rounded, color: MarglyColors.emeraldDark, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      isHi
                          ? 'टिकट ${_activeTicket!.ticketNumber} हल होकर बंद हो गया।'
                          : 'Ticket ${_activeTicket!.ticketNumber} resolved & closed.',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.8,
                        color: MarglyColors.emeraldDark,
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: isHi ? 'अपनी समस्या लिखें...' : 'Type your message...',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    MarglyPressScale(
                      pressedScale: 0.92,
                      child: IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: MarglyColors.royalBlue),
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble {
  final bool fromUser;
  final String text;
  const _ChatBubble({required this.fromUser, required this.text});
}
