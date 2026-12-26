import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../security/margly_security.dart';
import '../services/external_launcher.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';
import 'legal_dpdp_screens.dart';

/// Shared Material 3 Profile, App Settings, Legal Policies & DPDP Act 2023 Hub
/// used as a dedicated tab inside both Margly (Driver) and Margly Partner apps.
class MarglySettingsProfileScreen extends StatefulWidget {
  final String userName;
  final String phone;
  final String roleLabel;
  final bool isVerified;
  final bool isProOrFleet;
  final String? badgeText;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<String> onNameUpdated;
  final VoidCallback onLogout;
  final Widget? extraTopCard;

  const MarglySettingsProfileScreen({
    super.key,
    required this.userName,
    required this.phone,
    required this.roleLabel,
    required this.isVerified,
    required this.isProOrFleet,
    this.badgeText,
    required this.language,
    required this.onLanguageChanged,
    required this.onNameUpdated,
    required this.onLogout,
    this.extraTopCard,
  });

  @override
  State<MarglySettingsProfileScreen> createState() => _MarglySettingsProfileScreenState();
}

class _MarglySettingsProfileScreenState extends State<MarglySettingsProfileScreen> {
  bool _notificationsEnabled = true;
  bool _lowBandwidthMode = true;
  bool _revealPhone = false;

  void _editName(bool isHi) {
    final ctrl = TextEditingController(text: widget.userName);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isHi ? 'नाम अपडेट करें (DPDP सुधार)' : 'Edit Name (DPDP Right to Correction)'),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: isHi ? 'पूरा नाम' : 'Full name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isHi ? 'रद्द करें' : 'Cancel')),
          FilledButton(
            onPressed: () {
              final cleaned = MarglySecurity.sanitizeText(ctrl.text, maxLength: 60);
              if (cleaned.isNotEmpty) widget.onNameUpdated(cleaned);
              Navigator.pop(ctx);
            },
            child: Text(isHi ? 'सेव करें' : 'Save'),
          ),
        ],
      ),
    ).then((_) => ctrl.dispose());
  }

  void _openDoc(LegalDocType type) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MarglyLegalDocScreen(docType: type, language: widget.language)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final masked = MarglySecurity.maskPhone(widget.phone);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // M3 Profile Hero Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: MarglyColors.royalBlue,
                      child: Text(
                        widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : 'M',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.userName,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.edit_outlined, size: 17),
                                tooltip: isHi ? 'नाम बदलें' : 'Edit name',
                                onPressed: () => _editName(isHi),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                _revealPhone ? widget.phone : masked,
                                style: const TextStyle(fontSize: 13, color: MarglyColors.textSecondary),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(_revealPhone ? Icons.visibility_off : Icons.visibility, size: 16),
                                onPressed: () => setState(() => _revealPhone = !_revealPhone),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          VerifiedBadge(
                            label: widget.isVerified ? (isHi ? 'KYC वेरिफ़ाइड' : 'KYC Verified') : widget.roleLabel,
                            isPro: widget.isProOrFleet,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (widget.extraTopCard != null) ...[
              const SizedBox(height: 12),
              widget.extraTopCard!,
            ],

            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                isHi ? 'ऐप सेटिंग्स' : 'App settings',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MarglyColors.textMuted),
              ),
            ),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Row(
                      children: [
                        const Icon(Icons.translate, color: MarglyColors.royalBlue, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isHi ? 'भाषा (Language)' : 'Language',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                          ),
                        ),
                        SegmentedButton<AppLanguage>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: AppLanguage.hi, label: Text('हिंदी')),
                            ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                          ],
                          selected: {widget.language},
                          onSelectionChanged: (s) => widget.onLanguageChanged(s.first),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'SOS और जॉब नोटिफ़िकेशन' : 'SOS & Job Notifications', style: const TextStyle(fontWeight: FontWeight.w600)),
                    value: _notificationsEnabled,
                    onChanged: (v) => setState(() => _notificationsEnabled = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.signal_cellular_alt_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'लो-2G डेटा सेवर (फ़ोटो <200 KB)' : 'Low-2G Media Saver (<200 KB)', style: const TextStyle(fontWeight: FontWeight.w600)),
                    value: _lowBandwidthMode,
                    onChanged: (v) => setState(() => _lowBandwidthMode = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                isHi ? 'कानूनी नीतियाँ एवं DPDP Act, 2023' : 'Legal & DPDP Act, 2023 Compliance',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MarglyColors.textMuted),
              ),
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.shield_outlined, color: MarglyColors.emeraldDark),
                    title: Text(isHi ? 'DPDP सहमति एवं डेटा अधिकार' : 'DPDP Consent & Data Rights', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(isHi ? 'सहमति नियंत्रण, डेटा एक्सपोर्ट और डिलीट अनुरोध' : 'Granular consents, export & erasure'),
                    trailing: const Icon(Icons.chevron_right),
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
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'सेवा की शर्तें (Terms & Conditions)' : 'Terms & Conditions', style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDoc(LegalDocType.terms),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'गोपनीयता नीति (Privacy Policy)' : 'Privacy Policy', style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDoc(LegalDocType.privacy),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'रद्दीकरण एवं रिफ़ंड नीति' : 'Cancellation & Refund Policy', style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDoc(LegalDocType.refund),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.support_agent_outlined, color: MarglyColors.royalBlue),
                    title: Text(isHi ? 'शिकायत निवारण अधिकारी (Grievance)' : 'Grievance Redressal Officer', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('grievance@margly.in • 48h SLA'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDoc(LegalDocType.grievance),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_in_talk_outlined, color: MarglyColors.danger),
                    title: Text(isHi ? 'NHAI हाइवे हेल्पलाइन (1033)' : 'NHAI Highway Helpline (1033)', style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: const Icon(Icons.call, color: MarglyColors.danger),
                    onTap: () => ExternalLauncher.callNhaiHelpline(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: MarglyColors.textSecondary),
                    title: Text(isHi ? 'लॉग आउट करें' : 'Log out', style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: widget.onLogout,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Margly MVP v1.0.0 · Material 3 · DPDP Act, 2023',
                style: TextStyle(fontSize: 11.5, color: MarglyColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
