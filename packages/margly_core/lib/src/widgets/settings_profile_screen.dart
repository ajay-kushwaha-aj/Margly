import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../security/margly_security.dart';
import '../security/secure_storage_service.dart';
import '../services/external_launcher.dart';
import '../theme/margly_theme.dart';
import 'app_settings_screen.dart';
import 'common_widgets.dart';
import 'contact_us_screen.dart';
import 'emergency_contacts_screen.dart';
import 'faq_screen.dart';
import 'kyc_status_screen.dart';
import 'legal_dpdp_screens.dart';
import 'refer_and_earn_screen.dart';
import 'subscription_screen.dart';
import 'tickets_screen.dart';
import 'tutorials_screen.dart';

/// Minimal, quiet, premium Profile & Settings screen shared across Margly Driver & Partner apps.
/// Designed in an Apple/Linear-inspired grouped layout with hairline dividers and crisp hierarchy.
class MarglySettingsProfileScreen extends StatefulWidget {
  final String userName;
  final String phone;
  final String? userId;
  final String roleLabel;
  final bool isVerified;
  final bool isProOrFleet;
  final String? badgeText;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<String> onNameUpdated;
  final VoidCallback onLogout;
  final Widget? extraTopCard;
  final bool isPartner;
  final ValueChanged<bool>? onSubscriptionChanged;
  final List<MarglyRecentWorkItem> recentWork;
  final String supportPhone;
  final List<EmergencyContact>? emergencyContacts;
  final ValueChanged<List<EmergencyContact>>? onEmergencyContactsChanged;
  final String? appliedReferralCode;
  final ValueChanged<String>? onReferralCodeApplied;

  const MarglySettingsProfileScreen({
    super.key,
    required this.userName,
    required this.phone,
    this.userId,
    required this.roleLabel,
    required this.isVerified,
    required this.isProOrFleet,
    this.badgeText,
    required this.language,
    required this.onLanguageChanged,
    required this.onNameUpdated,
    required this.onLogout,
    this.extraTopCard,
    this.isPartner = false,
    this.onSubscriptionChanged,
    this.recentWork = const [],
    this.supportPhone = '+917510066167',
    this.emergencyContacts,
    this.onEmergencyContactsChanged,
    this.appliedReferralCode,
    this.onReferralCodeApplied,
  });

  @override
  State<MarglySettingsProfileScreen> createState() =>
      _MarglySettingsProfileScreenState();
}

class _MarglySettingsProfileScreenState
    extends State<MarglySettingsProfileScreen> {
  bool _notificationsEnabled = true;
  bool _lowBandwidthMode = true;
  bool _revealPhone = false;
  late List<EmergencyContact> _localEmergencyContacts;
  String? _localAppliedReferral;

  String? _savedUpiId;

  @override
  void initState() {
    super.initState();
    _localEmergencyContacts = widget.emergencyContacts != null
        ? List<EmergencyContact>.from(widget.emergencyContacts!)
        : const [];
    _localAppliedReferral = widget.appliedReferralCode;
    _loadSavedUpi();
  }

  Future<void> _loadSavedUpi() async {
    try {
      final v = await MarglySecureStorage.instance.read(key: 'margly_user_upi_id');
      if (mounted && v != null && v.trim().isNotEmpty) {
        setState(() => _savedUpiId = v.trim());
      }
    } catch (_) {}
  }

  String get _referralCode => MarglyReferralCode.forUser(
        userId: widget.userId ?? widget.userName,
        phone: widget.phone,
      );

  void _editName(bool isHi) {
    showDialog<void>(
      context: context,
      builder: (_) => _EditNameDialog(
        initialName: widget.userName,
        isHi: isHi,
        onSave: widget.onNameUpdated,
      ),
    );
  }

  void _openDoc(LegalDocType type) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            MarglyLegalDocScreen(docType: type, language: widget.language),
      ),
    );
  }

  void _openPaymentUpiSheet(bool isHi) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _PaymentUpiSheet(
        isHi: isHi,
        isPartner: widget.isPartner,
        initialUpi: _savedUpiId ?? '',
        onSave: (upi) async {
          if (upi.isEmpty) {
            await MarglySecureStorage.instance.delete(key: 'margly_user_upi_id');
            if (mounted) setState(() => _savedUpiId = null);
          } else {
            await MarglySecureStorage.instance
                .write(key: 'margly_user_upi_id', value: upi);
            if (mounted) setState(() => _savedUpiId = upi);
          }
        },
      ),
    );
  }

  void _openEmergencyContactsPage() {
    final current = widget.emergencyContacts ?? _localEmergencyContacts;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MarglyEmergencyContactsScreen(
          language: widget.language,
          isPartner: widget.isPartner,
          initialContacts: current,
          onContactsChanged: (updated) {
            setState(() => _localEmergencyContacts = updated);
            widget.onEmergencyContactsChanged?.call(updated);
          },
        ),
      ),
    );
  }

  void _openReferPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MarglyReferAndEarnScreen(
          language: widget.language,
          referralCode: _referralCode,
          userName: widget.userName,
          isPartner: widget.isPartner,
          initialAppliedCode:
              widget.appliedReferralCode ?? _localAppliedReferral,
          onCodeApplied: (code) {
            setState(() => _localAppliedReferral = code);
            widget.onReferralCodeApplied?.call(code);
          },
        ),
      ),
    );
  }

  void _openRateSheet(bool isHi) {
    int stars = 5;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isHi ? 'Margly को रेट करें' : 'Rate Margly',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final s = i + 1;
                  return IconButton(
                    icon: Icon(
                      s <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 36,
                    ),
                    onPressed: () => setLocal(() => stars = s),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SosPrimaryButton(
                label: isHi ? 'रेटिंग भेजें' : 'Submit rating',
                icon: Icons.thumb_up_alt_outlined,
                color: MarglyColors.royalBlue,
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isHi ? 'आपके फ़ीडबैक के लिए धन्यवाद!' : 'Thank you for rating Margly!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final masked = MarglySecurity.maskPhone(widget.phone);
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
          children: [
            // 1. Minimal Premium Tutorials Entry (FIRST inside Profile as requested)
            MarglyPressScale(
              pressedScale: 0.98,
              child: Material(
                color: accent,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyTutorialsScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isHi
                                    ? 'ट्यूटोरियल (Tutorials)'
                                    : 'Tutorials & Guides',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isHi
                                    ? '4 आसान वीडियो और स्टेप-बाय-स्टेप गाइड'
                                    : '4 short videos & step-by-step guides',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white.withValues(alpha: 0.75),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Profile Identity Card (Upgrades to Obsidian-Gold membership style for Pro/Fleet!)
            Container(
              decoration: BoxDecoration(
                color: widget.isProOrFleet ? MarglyColors.midnightSlate : Colors.white,
                gradient: widget.isProOrFleet
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                      )
                    : null,
                borderRadius: BorderRadius.circular(22),
                border: widget.isProOrFleet
                    ? Border.all(
                        color: const Color(0xFFFBBF24).withValues(alpha: 0.6),
                        width: 1.3,
                      )
                    : null,
                boxShadow: widget.isProOrFleet
                    ? [
                        BoxShadow(
                          color: MarglyColors.midnightSlate.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.isProOrFleet) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBBF24).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFFBBF24).withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                size: 13.5,
                                color: Color(0xFFFBBF24),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.badgeText ??
                                    (widget.isPartner ? 'PRO PARTNER' : 'FLEET PRO'),
                                style: const TextStyle(
                                  fontSize: 10.2,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFDE68A),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isHi ? 'प्रीमियम सदस्य' : 'Premium member',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isProOrFleet
                              ? const Color(0xFFFBBF24).withValues(alpha: 0.14)
                              : accent.withValues(alpha: 0.08),
                          border: Border.all(
                            color: widget.isProOrFleet
                                ? const Color(0xFFFBBF24)
                                : accent.withValues(alpha: 0.14),
                            width: 1.6,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            widget.userName.isNotEmpty
                                ? widget.userName[0].toUpperCase()
                                : 'M',
                            style: TextStyle(
                              color: widget.isProOrFleet
                                  ? const Color(0xFFFDE68A)
                                  : accent,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name + Inline Green Tick + Verified Badge!
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 7,
                              runSpacing: 4,
                              children: [
                                Text(
                                  widget.userName,
                                  style: TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                    color: widget.isProOrFleet
                                        ? Colors.white
                                        : MarglyColors.textPrimary,
                                  ),
                                ),
                                if (widget.isVerified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: widget.isProOrFleet
                                          ? MarglyColors.emerald.withValues(alpha: 0.2)
                                          : MarglyColors.emeraldTint,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_rounded,
                                          size: 13.5,
                                          color: widget.isProOrFleet
                                              ? MarglyColors.emerald
                                              : MarglyColors.emeraldDark,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          isHi ? 'वेरिफ़ाइड' : 'Verified',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: widget.isProOrFleet
                                                ? MarglyColors.emerald
                                                : MarglyColors.emeraldDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                InkWell(
                                  onTap: () => _editName(isHi),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.edit_outlined,
                                      size: 15,
                                      color: widget.isProOrFleet
                                          ? const Color(0xFF94A3B8)
                                          : MarglyColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  _revealPhone ? widget.phone : masked,
                                  style: TextStyle(
                                    fontSize: 12.8,
                                    color: widget.isProOrFleet
                                        ? const Color(0xFFCBD5E1)
                                        : MarglyColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => setState(
                                      () => _revealPhone = !_revealPhone),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      _revealPhone
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 14.5,
                                      color: widget.isProOrFleet
                                          ? const Color(0xFF94A3B8)
                                          : MarglyColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (widget.extraTopCard != null) ...[
              const SizedBox(height: 12),
              widget.extraTopCard!,
            ],

            // 3. Billing Section (dedicated section for Subscription Plans & Payment/Payout UPI)
            _SectionLabel(isHi ? 'बिलिंग' : 'Billing'),
            _GroupedSurface(
              children: [
                _MinimalRowTile(
                  icon: Icons.workspace_premium_outlined,
                  iconColor: widget.isProOrFleet
                      ? MarglyColors.emeraldDark
                      : MarglyColors.highwayOrange,
                  title: isHi ? 'सब्सक्रिप्शन प्लान' : 'Subscription plans',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglySubscriptionScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                        isCurrentPlanPaid: widget.isProOrFleet,
                        onPlanChanged: widget.onSubscriptionChanged ?? (_) {},
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: MarglyColors.royalBlue,
                  title: widget.isPartner
                      ? (isHi ? 'पेआउट बैंक / UPI' : 'Payout bank & UPI')
                      : (isHi ? 'पेमेंट और UPI' : 'Payment & UPI'),
                  onTap: () => _openPaymentUpiSheet(isHi),
                ),
              ],
            ),

            // 4. Account & Safety Section (unique, non-duplicated account controls)
            _SectionLabel(isHi ? 'खाता और सुरक्षा' : 'Account & Safety'),
            _GroupedSurface(
              children: [
                _MinimalRowTile(
                  icon: Icons.verified_user_outlined,
                  iconColor: MarglyColors.highwayOrange,
                  title: isHi ? 'KYC वेरिफ़िकेशन स्थिति' : 'KYC verification status',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyKycStatusScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.contact_phone_outlined,
                  iconColor: MarglyColors.royalBlue,
                  title: isHi ? 'आपातकालीन संपर्क' : 'Emergency contacts',
                  onTap: _openEmergencyContactsPage,
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.card_giftcard_outlined,
                  iconColor: MarglyColors.highwayOrange,
                  title: isHi ? 'रेफ़र करें और कमाएँ' : 'Refer & earn',
                  onTap: _openReferPage,
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.settings_outlined,
                  title: isHi ? 'सेटिंग्स (Settings)' : 'Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyAppSettingsScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                        initialNotifications: _notificationsEnabled,
                        initialLowBandwidth: _lowBandwidthMode,
                        onLanguageChanged: widget.onLanguageChanged,
                        onNotificationsChanged: (v) =>
                            setState(() => _notificationsEnabled = v),
                        onLowBandwidthChanged: (v) =>
                            setState(() => _lowBandwidthMode = v),
                        onDeleteAccount: widget.onLogout,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 5. Help & Support Section (single unified support home — zero duplicate labels!)
            _SectionLabel(isHi ? 'सहायता' : 'Help & Support'),
            _GroupedSurface(
              children: [
                _MinimalRowTile(
                  icon: Icons.support_agent_outlined,
                  iconColor: MarglyColors.emeraldDark,
                  title: isHi ? 'संपर्क करें (Contact Us)' : 'Contact us & Help',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyContactUsScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                        recentWork: widget.recentWork,
                        supportPhone: widget.supportPhone,
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.confirmation_number_outlined,
                  iconColor: MarglyColors.highwayOrange,
                  title: isHi ? 'मेरे टिकट और ग्रीवांस' : 'My tickets & grievances',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyTicketsScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.help_outline_rounded,
                  iconColor: MarglyColors.royalBlue,
                  title: isHi ? 'सामान्य सवाल (FAQs)' : 'FAQs & Help Guide',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyFaqScreen(
                        language: widget.language,
                        isPartner: widget.isPartner,
                        onOpenContact: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => MarglyContactUsScreen(
                              language: widget.language,
                              isPartner: widget.isPartner,
                              recentWork: widget.recentWork,
                              supportPhone: widget.supportPhone,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.phone_in_talk_outlined,
                  iconColor: MarglyColors.danger,
                  title: isHi
                      ? 'NHAI हेल्पलाइन (1033)'
                      : 'NHAI helpline (1033)',
                  onTap: () => ExternalLauncher.callNhaiHelpline(),
                ),
              ],
            ),

            // 6. Privacy & Legal Section
            _SectionLabel(
              isHi ? 'गोपनीयता एवं कानून' : 'Privacy & Legal',
            ),
            _GroupedSurface(
              children: [
                _MinimalRowTile(
                  icon: Icons.shield_outlined,
                  iconColor: MarglyColors.emeraldDark,
                  title: isHi
                      ? 'DPDP सहमति एवं डेटा अधिकार'
                      : 'DPDP consent & data rights',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarglyDpdpConsentScreen(
                        language: widget.language,
                        userName: widget.userName,
                        maskedPhone: masked,
                        roleLabel: widget.roleLabel,
                        onRequestAccountDeletion: widget.onLogout,
                      ),
                    ),
                  ),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.privacy_tip_outlined,
                  title: isHi ? 'गोपनीयता नीति' : 'Privacy Policy',
                  onTap: () => _openDoc(LegalDocType.privacy),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.description_outlined,
                  title: isHi ? 'सेवा की शर्तें' : 'Terms & Conditions',
                  onTap: () => _openDoc(LegalDocType.terms),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.receipt_long_outlined,
                  title: isHi ? 'रिफ़ंड एवं रद्दीकरण' : 'Refund & cancellation',
                  onTap: () => _openDoc(LegalDocType.refund),
                ),
                const _Hairline(),
                _MinimalRowTile(
                  icon: Icons.gavel_outlined,
                  title: isHi ? 'शिकायत निवारण' : 'Grievance officer',
                  onTap: () => _openDoc(LegalDocType.grievance),
                ),
              ],
            ),

            // 7. Feedback
            _SectionLabel(isHi ? 'अन्य' : 'More'),
            _GroupedSurface(
              children: [
                _MinimalRowTile(
                  icon: Icons.star_outline_rounded,
                  iconColor: const Color(0xFFD97706),
                  title: isHi ? 'ऐप को रेट करें' : 'Rate Margly',
                  onTap: () => _openRateSheet(isHi),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Standalone Red Sign Out Card (clean Apple/Uber convention)
            MarglyPressScale(
              pressedScale: 0.98,
              child: _GroupedSurface(
                children: [
                  _MinimalRowTile(
                    icon: Icons.logout_rounded,
                    iconColor: MarglyColors.danger,
                    titleColor: MarglyColors.danger,
                    title: isHi ? 'लॉग आउट' : 'Log out',
                    showChevron: false,
                    onTap: widget.onLogout,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),
            Center(
              child: Text(
                isHi
                    ? 'Margly v1.0.0 · लीगल ड्राफ़्ट (27 दिसंबर 2026)'
                    : 'Margly v1.0.0 · Legal Draft (27 Dec 2026)',
                style: const TextStyle(
                  fontSize: 11.2,
                  color: MarglyColors.textMuted,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 22, 6, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: MarglyColors.textMuted,
        ),
      ),
    );
  }
}

class _GroupedSurface extends StatelessWidget {
  final List<Widget> children;
  const _GroupedSurface({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 0.7,
      indent: 62,
      endIndent: 0,
      color: Color(0xFFEDF0F5),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  const _LeadingIcon(this.icon, {this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? MarglyColors.textSecondary;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: c),
    );
  }
}

class _MinimalRowTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final Color? titleColor;
  final String title;
  final VoidCallback onTap;
  final bool showChevron;

  const _MinimalRowTile({
    required this.icon,
    this.iconColor,
    this.titleColor,
    required this.title,
    required this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _LeadingIcon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: titleColor ?? MarglyColors.textPrimary,
                ),
              ),
            ),
            if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: Color(0xFF94A3B8),
              ),
          ],
        ),
      ),
    );
  }
}

/// Owns and safely disposes its [TextEditingController] after the dialog exit
/// animation completes, preventing `_dependents.isEmpty` assertions.
class _EditNameDialog extends StatefulWidget {
  final String initialName;
  final bool isHi;
  final ValueChanged<String> onSave;

  const _EditNameDialog({
    required this.initialName,
    required this.isHi,
    required this.onSave,
  });

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final cleaned = MarglySecurity.sanitizeText(_ctrl.text, maxLength: 60);
    if (cleaned.isNotEmpty) {
      widget.onSave(cleaned);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isHi ? 'नाम अपडेट करें' : 'Update name',
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
      ),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: widget.isHi ? 'पूरा नाम' : 'Full name',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.isHi ? 'रद्द करें' : 'Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isHi ? 'सेव करें' : 'Save'),
        ),
      ],
    );
  }
}

/// Real editable UPI ID sheet backed by [MarglySecureStorage] (no fake demo UPI).
class _PaymentUpiSheet extends StatefulWidget {
  final bool isHi;
  final bool isPartner;
  final String initialUpi;
  final Future<void> Function(String upi) onSave;

  const _PaymentUpiSheet({
    required this.isHi,
    required this.isPartner,
    required this.initialUpi,
    required this.onSave,
  });

  @override
  State<_PaymentUpiSheet> createState() => _PaymentUpiSheetState();
}

class _PaymentUpiSheetState extends State<_PaymentUpiSheet> {
  late final TextEditingController _upiCtrl;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _upiCtrl = TextEditingController(text: widget.initialUpi);
  }

  @override
  void dispose() {
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final val = _upiCtrl.text.trim();
    if (val.isNotEmpty && !RegExp(r'^[a-zA-Z0-9._-]{2,}@[a-zA-Z]{2,}$').hasMatch(val)) {
      setState(() {
        _error = widget.isHi
            ? 'सही UPI ID दर्ज करें (जैसे name@okaxis या 9876543210@ybl)'
            : 'Enter a valid UPI ID (e.g. name@okaxis or 9876543210@ybl)';
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onSave(val);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          val.isEmpty
              ? (widget.isHi ? 'UPI ID हटा दी गई' : 'UPI ID removed')
              : (widget.isHi ? 'UPI ID सुरक्षित सेव हो गई' : 'UPI ID saved securely'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 26 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isPartner
                ? (isHi ? 'पेआउट बैंक / UPI खाता' : 'Payout bank & UPI account')
                : (isHi ? 'पेमेंट माध्यम और UPI' : 'Payment methods & UPI'),
            style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            isHi
                ? 'अपनी असली UPI ID दर्ज करें (सुरक्षित लोकल स्टोरेज में सेव होगी)'
                : 'Enter your real UPI ID (stored encrypted on this device)',
            style: const TextStyle(fontSize: 12.2, color: MarglyColors.textMuted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _upiCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: isHi ? 'आपकी UPI ID' : 'Your UPI ID',
              hintText: 'yourname@okaxis',
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              errorText: _error,
              suffixIcon: _upiCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _upiCtrl.clear();
                        setState(() => _error = null);
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 10),
          Material(
            color: MarglyColors.pearlCanvas,
            borderRadius: BorderRadius.circular(14),
            child: ListTile(
              leading: const Icon(Icons.payments_outlined, color: MarglyColors.emeraldDark),
              title: Text(
                isHi ? 'नकद (Cash)' : 'Cash payment',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                isHi ? 'सीधे मैकेनिक को भुगतान' : 'Pay mechanic directly on site',
              ),
            ),
          ),
          const SizedBox(height: 16),
          SosPrimaryButton(
            label: _saving
                ? (isHi ? 'सेव हो रहा है...' : 'Saving...')
                : (isHi ? 'UPI ID सेव करें' : 'Save UPI ID'),
            icon: Icons.check_rounded,
            color: MarglyColors.royalBlue,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
