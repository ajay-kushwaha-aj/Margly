import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../security/secure_storage_service.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Dedicated clean App Settings screen opened from Profile -> Settings.
class MarglyAppSettingsScreen extends StatefulWidget {
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final bool isPartner;
  final bool initialNotifications;
  final bool initialLowBandwidth;
  final ValueChanged<bool>? onNotificationsChanged;
  final ValueChanged<bool>? onLowBandwidthChanged;
  final VoidCallback? onDeleteAccount;

  const MarglyAppSettingsScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    this.isPartner = false,
    this.initialNotifications = true,
    this.initialLowBandwidth = true,
    this.onNotificationsChanged,
    this.onLowBandwidthChanged,
    this.onDeleteAccount,
  });

  @override
  State<MarglyAppSettingsScreen> createState() =>
      _MarglyAppSettingsScreenState();
}

class _MarglyAppSettingsScreenState extends State<MarglyAppSettingsScreen> {
  late AppLanguage _lang;
  late bool _notifications;
  late bool _lowBandwidth;
  bool _sirenVibration = true;

  @override
  void initState() {
    super.initState();
    _lang = widget.language;
    _notifications = widget.initialNotifications;
    _lowBandwidth = widget.initialLowBandwidth;
  }

  void _confirmDeleteAccount(BuildContext context, bool isHi) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MarglyColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_forever_rounded,
                      color: MarglyColors.danger,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isHi
                          ? 'अकाउंट और डेटा हमेशा के लिए हटाएँ?'
                          : 'Delete account & data permanently?',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                isHi
                    ? 'DPDP Act 2023 के तहत आपका नाम, मोबाइल नंबर, आधार मास्क्ड डेटा और लोकेशन रिकॉर्ड एनोनिमाइज़/हटा दिए जाएँगे। GST इनवॉइस कानून के अनुसार सुरक्षित रहेंगे।'
                    : 'Under DPDP Act 2023, your name, mobile number, masked Aadhaar reference, and location history will be anonymized/deleted. GST invoices remain retained as required by Indian tax law.',
                style: const TextStyle(
                  fontSize: 13,
                  color: MarglyColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(isHi ? 'रद्द करें' : 'Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: MarglyColors.danger,
                      ),
                      onPressed: () async {
                        final nav = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(ctx);
                        try {
                          await MarglySecureStorage.instance.deleteAll();
                        } catch (_) {
                          // Never block account deletion if local keystore is unavailable.
                        }
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              isHi
                                  ? 'अकाउंट हटाने का अनुरोध दर्ज — सुरक्षित लॉग आउट किया गया'
                                  : 'Account deletion requested & local tokens cleared',
                            ),
                          ),
                        );
                        if (nav.canPop()) nav.pop();
                        widget.onDeleteAccount?.call();
                      },
                      child: Text(
                        isHi ? 'हाँ, हटाएँ' : 'Yes, delete',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = _lang == AppLanguage.hi;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: widget.isPartner
            ? MarglyColors.midnightSlate
            : MarglyColors.royalBlue,
        title: Text(
          isHi ? 'सेटिंग्स' : 'Settings',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
            children: [
              _SettingsSectionLabel(isHi ? 'भाषा और प्रदर्शन' : 'Language & Display'),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const _SettingsIcon(Icons.translate_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHi ? 'ऐप की भाषा' : 'App language',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: MarglyColors.textPrimary,
                              ),
                            ),
                            Text(
                              isHi ? 'हिंदी या English चुनें' : 'Choose Hindi or English',
                              style: const TextStyle(
                                fontSize: 11.8,
                                color: MarglyColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SegmentedButton<AppLanguage>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: const [
                          ButtonSegment(value: AppLanguage.hi, label: Text('हिंदी')),
                          ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                        ],
                        selected: {_lang},
                        onSelectionChanged: (s) {
                          setState(() => _lang = s.first);
                          widget.onLanguageChanged(s.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              _SettingsSectionLabel(isHi ? 'नोटिफ़िकेशन और अलर्ट' : 'Notifications & Alerts'),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _SettingsSwitchRow(
                      icon: Icons.notifications_none_rounded,
                      title: isHi ? 'SOS और जॉब अलर्ट' : 'SOS & job alerts',
                      subtitle: isHi
                          ? 'ब्रेकडाउन अपडेट व OTP सूचनाएँ'
                          : 'Dispatch status and OTP notifications',
                      value: _notifications,
                      onChanged: (v) {
                        setState(() => _notifications = v);
                        widget.onNotificationsChanged?.call(v);
                      },
                    ),
                    if (widget.isPartner) ...[
                      const Divider(height: 1, indent: 62, color: Color(0xFFEDF0F5)),
                      _SettingsSwitchRow(
                        icon: Icons.vibration_rounded,
                        title: isHi ? 'सायरन के साथ वाइब्रेशन' : 'Siren vibration',
                        subtitle: isHi
                            ? 'नए SOS पर फ़ोन ज़ोर से वाइब्रेट होगा'
                            : 'Vibrate strongly on incoming SOS siren',
                        value: _sirenVibration,
                        onChanged: (v) => setState(() => _sirenVibration = v),
                      ),
                    ],
                  ],
                ),
              ),

              _SettingsSectionLabel(isHi ? 'नेटवर्क और डेटा' : 'Network & Data'),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: _SettingsSwitchRow(
                  icon: Icons.data_saver_on_rounded,
                  title: isHi ? 'लो-2G डेटा सेवर (<200 KB)' : 'Low-2G data saver (<200 KB)',
                  subtitle: isHi
                      ? 'धीमे हाइवे नेटवर्क पर फ़ोटो जल्दी भेजें'
                      : 'Compress uploads for weak highway signals',
                  value: _lowBandwidth,
                  onChanged: (v) {
                    setState(() => _lowBandwidth = v);
                    widget.onLowBandwidthChanged?.call(v);
                  },
                ),
              ),

              if (widget.isPartner) ...[
                _SettingsSectionLabel(isHi ? 'फ़ोन बैटरी टिप' : 'Device Reliability'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MarglyColors.warningTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.battery_saver_rounded, color: MarglyColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isHi
                              ? 'लॉक-स्क्रीन पर तेज़ सायरन सुनने के लिए फ़ोन सेटिंग्स में Margly Partner की बैटरी "Unrestricted" रखें।'
                              : 'Set Margly Partner battery usage to "Unrestricted" so locked-screen SOS sirens ring reliably.',
                          style: const TextStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              _SettingsSectionLabel(
                isHi ? 'डेटा और गोपनीयता (DPDP Act 2023)' : 'Data & Privacy (DPDP Act 2023)',
              ),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _confirmDeleteAccount(context, isHi),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: MarglyColors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: MarglyColors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isHi
                                    ? 'मेरा अकाउंट और डेटा हटाएँ'
                                    : 'Delete my account & data',
                                style: const TextStyle(
                                  fontSize: 14.2,
                                  fontWeight: FontWeight.w700,
                                  color: MarglyColors.danger,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                isHi
                                    ? 'सभी निजी डेटा और लॉगिन टोकन सुरक्षित रूप से मिटाएँ'
                                    : 'Anonymize personal data & clear secure tokens',
                                style: const TextStyle(
                                  fontSize: 11.6,
                                  color: MarglyColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: MarglyColors.danger,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 26),
              MarglyPressScale(
                pressedScale: 0.97,
                child: Center(
                  child: Text(
                    isHi
                        ? 'Margly v1.0.0 · सभी सेटिंग्स सुरक्षित हैं'
                        : 'Margly v1.0.0 · Settings saved locally',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: MarglyColors.textMuted,
                    ),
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

class _SettingsSectionLabel extends StatelessWidget {
  final String text;
  const _SettingsSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 8),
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

class _SettingsIcon extends StatelessWidget {
  final IconData icon;
  const _SettingsIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: MarglyColors.textSecondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: MarglyColors.textSecondary),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _SettingsIcon(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.2,
                    fontWeight: FontWeight.w600,
                    color: MarglyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.8,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
