import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../services/share_service.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Full Refer & Earn screen with a deterministic, unique `Margly...` code per user,
/// Copy/WhatsApp share actions, reward stats, friend-code redemption, and referral history.
class MarglyReferAndEarnScreen extends StatefulWidget {
  final AppLanguage language;
  final String referralCode;
  final String userName;
  final bool isPartner;
  final String? initialAppliedCode;
  final ValueChanged<String>? onCodeApplied;

  const MarglyReferAndEarnScreen({
    super.key,
    required this.language,
    required this.referralCode,
    required this.userName,
    this.isPartner = false,
    this.initialAppliedCode,
    this.onCodeApplied,
  });

  @override
  State<MarglyReferAndEarnScreen> createState() =>
      _MarglyReferAndEarnScreenState();
}

class _MarglyReferAndEarnScreenState extends State<MarglyReferAndEarnScreen> {
  final _applyCtrl = TextEditingController();
  bool _copied = false;
  String? _appliedCode;
  String? _applyError;

  static const List<ReferralEntry> _demoReferrals = [
    ReferralEntry(
      name: 'Suresh Kumar',
      maskedPhone: '+91****4821',
      dateLabel: '18 Dec 2026',
      rewardInr: 100,
      isCompleted: true,
    ),
    ReferralEntry(
      name: 'Imran Khan',
      maskedPhone: '+91****9034',
      dateLabel: '12 Dec 2026',
      rewardInr: 100,
      isCompleted: true,
    ),
    ReferralEntry(
      name: 'Balwinder Singh',
      maskedPhone: '+91****6172',
      dateLabel: '24 Dec 2026',
      rewardInr: 100,
      isCompleted: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _appliedCode = widget.initialAppliedCode;
  }

  @override
  void dispose() {
    _applyCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyCode(bool isHi) async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: widget.referralCode));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi
              ? 'कोड ${widget.referralCode} कॉपी हो गया!'
              : 'Copied code ${widget.referralCode}!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _shareOnWhatsApp(bool isHi) {
    HapticFeedback.mediumImpact();
    MarglyShareService.shareAppReferral(
      isPartner: widget.isPartner,
      isHi: isHi,
      referralCode: widget.referralCode,
      userName: widget.userName,
      preferWhatsApp: true,
    );
  }

  void _shareWithChooser(bool isHi) {
    HapticFeedback.lightImpact();
    MarglyShareService.shareAppReferral(
      isPartner: widget.isPartner,
      isHi: isHi,
      referralCode: widget.referralCode,
      userName: widget.userName,
      preferWhatsApp: false,
    );
  }

  void _applyFriendCode(bool isHi) {
    final entered = _applyCtrl.text.trim();
    if (!MarglyReferralCode.isValid(entered)) {
      setState(() {
        _applyError = isHi
            ? 'कोड "Margly" से शुरू होना चाहिए (उदा. Margly7K4MP9)'
            : 'Code must start with "Margly" (e.g. Margly7K4MP9)';
      });
      return;
    }
    if (entered.toLowerCase() == widget.referralCode.toLowerCase()) {
      setState(() {
        _applyError = isHi
            ? 'आप अपना ही रेफ़रल कोड लागू नहीं कर सकते'
            : 'You cannot apply your own referral code';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _applyError = null;
      _appliedCode = entered;
    });
    widget.onCodeApplied?.call(entered);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi
              ? 'रेफ़रल कोड $entered सफलतापूर्वक लागू हो गया! (₹100 बोनस अनलॉक)'
              : 'Referral code $entered applied! (₹100 bonus unlocked)',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;
    final completedCount = _demoReferrals.where((e) => e.isCompleted).length;
    final earnedTotal = _demoReferrals
        .where((e) => e.isCompleted)
        .fold<int>(0, (sum, e) => sum + e.rewardInr);

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: accent,
        title: Text(
          isHi ? 'रेफ़र और कमाएँ' : 'Refer & Earn',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
            children: [
              // 1. Hero Reward Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.isPartner
                        ? const [Color(0xFF0F172A), Color(0xFF1E3A5F)]
                        : const [Color(0xFF0A2463), Color(0xFF1E40AF)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.22),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: MarglyColors.highwayOrange,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.card_giftcard_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isHi ? '₹100 + ₹100 बोनस' : '₹100 + ₹100 REWARD',
                            style: const TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isHi
                          ? 'हर साथी पर ₹100 कमाएँ'
                          : 'Earn ₹100 for every friend',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.isPartner
                          ? (isHi
                              ? 'अपने साथी मैकेनिक या गैराज को अपना यूनिक Margly कोड भेजें — पहली जॉब पूरी होते ही दोनों को ₹100 का लाभ!'
                              : 'Share your unique Margly code with fellow mechanics — both earn ₹100 credit after the first completed job.')
                          : (isHi
                              ? 'अपने साथी ड्राइवर या ट्रक मालिक को अपना यूनिक Margly कोड भेजें — पहली जॉब पूरी होते ही दोनों को ₹100 का फ़ायदा!'
                              : 'Invite fellow drivers or truck owners with your unique Margly code — both earn ₹100 after the first completed job.'),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Unique Referral Code Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MarglyColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          isHi ? 'आपका यूनिक रेफ़रल कोड' : 'YOUR UNIQUE REFERRAL CODE',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: MarglyColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: MarglyColors.emeraldTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isHi ? 'सिर्फ़ आपके लिए' : 'Unique to you',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.emeraldDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.25),
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: SelectableText(
                              widget.referralCode,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1,
                                color: accent,
                              ),
                            ),
                          ),
                          MarglyPressScale(
                            pressedScale: 0.92,
                            child: FilledButton.tonalIcon(
                              onPressed: () => _copyCode(isHi),
                              style: FilledButton.styleFrom(
                                backgroundColor: _copied
                                    ? MarglyColors.emeraldTint
                                    : Colors.white,
                                foregroundColor: _copied
                                    ? MarglyColors.emeraldDark
                                    : accent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: Icon(
                                _copied
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                size: 17,
                              ),
                              label: Text(
                                _copied
                                    ? (isHi ? 'कॉपी' : 'Copied')
                                    : (isHi ? 'कॉपी करें' : 'Copy'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: MarglyPressScale(
                            pressedScale: 0.96,
                            child: SizedBox(
                              height: 50,
                              child: FilledButton.icon(
                                onPressed: () => _shareOnWhatsApp(isHi),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF25D366),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const MarglyWhatsAppIcon(size: 19),
                                label: Text(
                                  isHi
                                      ? 'WhatsApp शेयर'
                                      : 'Share on WhatsApp',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: MarglyPressScale(
                            pressedScale: 0.96,
                            child: SizedBox(
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed: () => _shareWithChooser(isHi),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: accent,
                                  side: BorderSide(color: accent.withValues(alpha: 0.35)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.share_rounded, size: 17),
                                label: Text(
                                  isHi ? 'अन्य' : 'More',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Official Branded Share Banner Preview (sent with WhatsApp/Share!)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MarglyColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 16,
                          color: widget.isPartner
                              ? MarglyColors.emeraldDark
                              : MarglyColors.royalBlue,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isHi
                                ? 'ऑफ़िशियल शेयर बैनर प्रीव्यू'
                                : 'Official share banner preview',
                            style: const TextStyle(
                              fontSize: 12.6,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: MarglyColors.emeraldTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            widget.isPartner ? 'PARTNER' : 'DRIVER',
                            style: const TextStyle(
                              fontSize: 9.8,
                              fontWeight: FontWeight.w900,
                              color: MarglyColors.emeraldDark,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isHi
                          ? 'शेयर करते समय यह ऑफ़िशियल बैनर और आपका कोड साथ में जाएगा ताकि साथी को भरोसा हो।'
                          : 'This official branded banner is attached automatically when you share.',
                      style: const TextStyle(
                        fontSize: 11.4,
                        color: MarglyColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AspectRatio(
                        aspectRatio: 1200 / 630,
                        child: Image.asset(
                          MarglyShareService.bannerAssetPath(
                            isPartner: widget.isPartner,
                          ),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: accent,
                            alignment: Alignment.center,
                            child: Text(
                              widget.isPartner ? 'Margly Partner' : 'Margly',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. Referral Stats Strip
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: isHi ? 'आमंत्रित' : 'Invited',
                      value: '${_demoReferrals.length}',
                      icon: Icons.group_add_outlined,
                      color: MarglyColors.royalBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: isHi ? 'सफल' : 'Completed',
                      value: '$completedCount',
                      icon: Icons.verified_outlined,
                      color: MarglyColors.emeraldDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: isHi ? 'कुल कमाई' : 'Earned',
                      value: '₹$earnedTotal',
                      icon: Icons.account_balance_wallet_outlined,
                      color: MarglyColors.highwayOrange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 4. Apply Friend's Referral Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHi
                          ? 'क्या आपके पास दोस्त का कोड है?'
                          : 'Have a friend\'s referral code?',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_appliedCode != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: MarglyColors.emeraldTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: MarglyColors.emeraldDark,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isHi
                                    ? 'कोड $_appliedCode लागू है • ₹100 बोनस सक्रिय'
                                    : 'Code $_appliedCode applied • ₹100 bonus active',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: MarglyColors.emeraldDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _applyCtrl,
                              textCapitalization: TextCapitalization.none,
                              decoration: InputDecoration(
                                hintText: isHi
                                    ? 'उदा. Margly7K4MP9'
                                    : 'e.g. Margly7K4MP9',
                                filled: true,
                                fillColor: const Color(0xFFF4F6F9),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          MarglyPressScale(
                            pressedScale: 0.95,
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: () => _applyFriendCode(isHi),
                                style: FilledButton.styleFrom(
                                  backgroundColor: accent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isHi ? 'लागू करें' : 'Apply',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_applyError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _applyError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: MarglyColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 5. How it Works
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  isHi ? 'यह कैसे काम करता है?' : 'HOW IT WORKS',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _StepTile(
                      step: '1',
                      color: MarglyColors.royalBlue,
                      title: isHi
                          ? 'अपना यूनिक Margly कोड शेयर करें'
                          : 'Share your unique Margly code',
                      subtitle: isHi
                          ? 'WhatsApp या कॉपी करके साथी ड्राइवर/मैकेनिक को भेजें'
                          : 'Send via WhatsApp or copy to any driver or mechanic',
                    ),
                    const _ThinDivider(),
                    _StepTile(
                      step: '2',
                      color: MarglyColors.highwayOrange,
                      title: isHi
                          ? 'साथी साइन-अप करके पहली जॉब पूरी करें'
                          : 'Friend signs up & completes first job',
                      subtitle: isHi
                          ? 'लॉगिन या प्रोफ़ाइल में आपका कोड लागू होना चाहिए'
                          : 'They apply your code during signup or inside Profile',
                    ),
                    const _ThinDivider(),
                    _StepTile(
                      step: '3',
                      color: MarglyColors.emeraldDark,
                      title: isHi
                          ? 'दोनों को ₹100 का क्रेडिट तुरंत मिलेगा'
                          : 'Both instantly earn ₹100 credit',
                      subtitle: isHi
                          ? 'अगली सेवा या Pro सब्सक्रिप्शन में उपयोग करें'
                          : 'Redeemable on service fees or Pro/Fleet plans',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 6. Recent Referrals
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  isHi ? 'हालिया रेफ़रल (डेमो)' : 'RECENT REFERRALS (DEMO)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: _demoReferrals.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final r = entry.value;
                    return Column(
                      children: [
                        if (idx > 0)
                          const Divider(
                            height: 1,
                            thickness: 0.7,
                            indent: 64,
                            color: Color(0xFFEDF0F5),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: r.isCompleted
                                    ? MarglyColors.emeraldTint
                                    : MarglyColors.orangeTint,
                                child: Text(
                                  r.name[0],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: r.isCompleted
                                        ? MarglyColors.emeraldDark
                                        : MarglyColors.highwayOrange,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: MarglyColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${r.maskedPhone} • ${r.dateLabel}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: MarglyColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: r.isCompleted
                                      ? MarglyColors.emeraldTint
                                      : const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  r.isCompleted
                                      ? '+₹${r.rewardInr}'
                                      : (isHi ? 'लंबित' : 'Pending'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: r.isCompleted
                                        ? MarglyColors.emeraldDark
                                        : const Color(0xFFC2410C),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isHi
                    ? 'नोट: रेफ़रल रिवॉर्ड (डेमो मोड) वास्तविक जॉब पूरा होने के बाद ही खाते में जुड़ता है। दुरुपयोग या डुप्लिकेट खातों पर बोनस रद्द हो सकता है।'
                    : 'Note: In demo mode, referral stats are illustrative. Live credits apply after verified first job completion. Anti-abuse rules apply.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.2,
                  height: 1.4,
                  color: MarglyColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: MarglyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: MarglyColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final String step;
  final Color color;
  final String title;
  final String subtitle;

  const _StepTile({
    required this.step,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.8,
                    fontWeight: FontWeight.w700,
                    color: MarglyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThinDivider extends StatelessWidget {
  const _ThinDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 12,
      thickness: 0.7,
      indent: 40,
      color: Color(0xFFEDF0F5),
    );
  }
}
