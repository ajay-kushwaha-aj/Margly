import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Clean, minimal, trust-building App Permissions screen shown after onboarding
/// before login so drivers and mechanics clearly understand why Location,
/// Notifications, Mic/Camera (and Battery for Partners) are requested.
class MarglyPermissionsScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final VoidCallback onContinue;
  final bool isPartner;

  const MarglyPermissionsScreen({
    super.key,
    required this.language,
    required this.onToggleLanguage,
    required this.onContinue,
    this.isPartner = false,
  });

  @override
  State<MarglyPermissionsScreen> createState() =>
      _MarglyPermissionsScreenState();
}

class _MarglyPermissionsScreenState extends State<MarglyPermissionsScreen> {
  bool _locationAllowed = false;
  bool _notifAllowed = false;
  bool _mediaAllowed = false;
  bool _batteryAllowed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _syncCurrentStatuses();
  }

  Future<void> _syncCurrentStatuses() async {
    try {
      final loc = await Permission.locationWhenInUse.status;
      final notif = await Permission.notification.status;
      final cam = await Permission.camera.status;
      final mic = await Permission.microphone.status;
      final bat = widget.isPartner
          ? await Permission.ignoreBatteryOptimizations.status
          : PermissionStatus.denied;
      if (!mounted) return;
      setState(() {
        _locationAllowed = loc.isGranted;
        _notifAllowed = notif.isGranted;
        _mediaAllowed = cam.isGranted && mic.isGranted;
        _batteryAllowed = bat.isGranted;
      });
    } on MissingPluginException {
      // Headless widget test environment
    } catch (_) {}
  }

  void _showSettingsPrompt(String msgHi, String msgEn) {
    if (!mounted) return;
    final isHi = widget.language == AppLanguage.hi;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isHi ? msgHi : msgEn),
        action: SnackBarAction(
          label: isHi ? 'Settings' : 'Settings',
          onPressed: () {
            openAppSettings();
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _requestLocation() async {
    HapticFeedback.selectionClick();
    try {
      final status = await Permission.locationWhenInUse.request();
      if (!mounted) return;
      setState(() => _locationAllowed = status.isGranted);
      if (status.isPermanentlyDenied) {
        _showSettingsPrompt(
          'लोकेशन अनुमति फ़ोन Settings से चालू करें।',
          'Enable Location permission from phone Settings.',
        );
      }
    } on MissingPluginException {
      if (mounted) setState(() => _locationAllowed = true);
    } on UnsupportedError {
      if (mounted) setState(() => _locationAllowed = true);
    } catch (_) {
      // Never block UI progression if OS channel is unavailable.
    }
  }

  Future<void> _requestNotifications() async {
    HapticFeedback.selectionClick();
    try {
      final status = await Permission.notification.request();
      if (!mounted) return;
      setState(() => _notifAllowed = status.isGranted);
      if (status.isPermanentlyDenied) {
        _showSettingsPrompt(
          'नोटिफ़िकेशन अनुमति फ़ोन Settings से चालू करें।',
          'Enable Notification permission from phone Settings.',
        );
      }
    } on MissingPluginException {
      if (mounted) setState(() => _notifAllowed = true);
    } on UnsupportedError {
      if (mounted) setState(() => _notifAllowed = true);
    } catch (_) {}
  }

  Future<void> _requestMedia() async {
    HapticFeedback.selectionClick();
    try {
      final statuses = await [Permission.camera, Permission.microphone].request();
      final ok = (statuses[Permission.camera]?.isGranted ?? false) &&
          (statuses[Permission.microphone]?.isGranted ?? false);
      if (!mounted) return;
      setState(() => _mediaAllowed = ok);
      if ((statuses[Permission.camera]?.isPermanentlyDenied ?? false) ||
          (statuses[Permission.microphone]?.isPermanentlyDenied ?? false)) {
        _showSettingsPrompt(
          'कैमरा और माइक्रोफ़ोन अनुमति Settings से चालू करें।',
          'Enable Camera & Mic permissions from Settings.',
        );
      }
    } on MissingPluginException {
      if (mounted) setState(() => _mediaAllowed = true);
    } on UnsupportedError {
      if (mounted) setState(() => _mediaAllowed = true);
    } catch (_) {}
  }

  Future<void> _requestBattery() async {
    HapticFeedback.selectionClick();
    try {
      final status = await Permission.ignoreBatteryOptimizations.request();
      if (!mounted) return;
      setState(() => _batteryAllowed = status.isGranted);
    } on MissingPluginException {
      if (mounted) setState(() => _batteryAllowed = true);
    } on UnsupportedError {
      if (mounted) setState(() => _batteryAllowed = true);
    } catch (_) {}
  }

  Future<void> _grantAllAndContinue() async {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    try {
      await _requestLocation();
      await _requestNotifications();
      await _requestMedia();
      if (widget.isPartner) {
        await _requestBattery();
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onContinue();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.emeraldDark : MarglyColors.royalBlue;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar
                  Row(
                    children: [
                      const Spacer(),
                      LanguageTogglePill(
                        current: widget.language,
                        darkBg: false,
                        onToggle: widget.onToggleLanguage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Clean Header Icon + Title
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.security_rounded, color: accent, size: 28),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isHi ? 'कुछ ज़रूरी अनुमतियाँ' : 'Allow quick permissions',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: MarglyColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isHi
                        ? 'तेज़ और सुरक्षित हाइवे सहायता के लिए ये अनुमतियाँ ज़रूरी हैं।'
                        : 'These permissions help us dispatch faster and keep you safe.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: MarglyColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Clean Permission Cards List
                  Expanded(
                    child: ListView(
                      children: [
                        _PermissionCard(
                          icon: Icons.location_on_rounded,
                          color: MarglyColors.highwayOrange,
                          title: isHi ? 'सटीक लोकेशन (GPS)' : 'Precise Location',
                          badge: isHi ? 'ज़रूरी' : 'Required',
                          subtitle: widget.isPartner
                              ? (isHi
                                  ? 'आसपास के ख़राब ट्रकों का SOS अलर्ट पाने के लिए'
                                  : 'Receive SOS alerts from nearby broken-down trucks')
                              : (isHi
                                  ? 'हाइवे पर आपके ट्रक की सही जगह मैकेनिक को भेजने के लिए'
                                  : 'Pin your exact highway spot for fast mechanic arrival'),
                          allowed: _locationAllowed,
                          onTap: _requestLocation,
                        ),
                        const SizedBox(height: 10),
                        _PermissionCard(
                          icon: Icons.notifications_active_rounded,
                          color: MarglyColors.royalBlue,
                          title: isHi ? 'नोटिफ़िकेशन और अलर्ट' : 'Notifications & Alerts',
                          badge: isHi ? 'ज़रूरी' : 'Required',
                          subtitle: widget.isPartner
                              ? (isHi
                                  ? 'लॉक स्क्रीन पर तेज़ SOS सायरन और जॉब सूचना के लिए'
                                  : 'Loud SOS siren alerts and job updates on lock screen')
                              : (isHi
                                  ? 'मैकेनिक आने का समय, OTP और बिल अपडेट के लिए'
                                  : 'Live ETA updates, arrival alerts and invoice status'),
                          allowed: _notifAllowed,
                          onTap: _requestNotifications,
                        ),
                        const SizedBox(height: 10),
                        _PermissionCard(
                          icon: Icons.mic_rounded,
                          color: MarglyColors.emeraldDark,
                          title: isHi ? 'माइक्रोफ़ोन और कैमरा' : 'Mic & Camera',
                          badge: isHi ? 'वैकल्पिक' : 'Optional',
                          subtitle: isHi
                              ? 'समस्या बोलकर बताने (Voice Note) और फ़ोटो भेजने के लिए'
                              : 'Record voice notes and attach breakdown photos easily',
                          allowed: _mediaAllowed,
                          onTap: _requestMedia,
                        ),
                        if (widget.isPartner) ...[
                          const SizedBox(height: 10),
                          _PermissionCard(
                            icon: Icons.battery_saver_rounded,
                            color: MarglyColors.warning,
                            title: isHi ? 'बैकग्राउंड बैटरी (Unrestricted)' : 'Unrestricted Battery',
                            badge: isHi ? 'सुझाया गया' : 'Recommended',
                            subtitle: isHi
                                ? 'रात में फ़ोन लॉक होने पर भी SOS सायरन तुरंत बजे'
                                : 'Ensures night SOS sirens wake your screen reliably',
                            allowed: _batteryAllowed,
                            onTap: _requestBattery,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  SosPrimaryButton(
                    label: isHi ? 'अनुमति दें और आगे बढ़ें' : 'Allow & Continue',
                    icon: Icons.check_circle_outline_rounded,
                    color: accent,
                    onPressed: _grantAllAndContinue,
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: widget.onContinue,
                      child: Text(
                        isHi ? 'अभी छोड़ें' : 'Skip for now',
                        style: const TextStyle(
                          color: MarglyColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String badge;
  final String subtitle;
  final bool allowed;
  final VoidCallback onTap;

  const _PermissionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.allowed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.975,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: allowed
                    ? MarglyColors.emerald
                    : MarglyColors.border,
                width: allowed ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (allowed ? MarglyColors.emeraldDark : color)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    allowed ? Icons.check_rounded : icon,
                    color: allowed ? MarglyColors.emeraldDark : color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.2,
                                fontWeight: FontWeight.w800,
                                color: MarglyColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: allowed
                                  ? MarglyColors.emeraldTint
                                  : MarglyColors.pearlCanvas,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              allowed ? 'ON' : badge,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: allowed
                                    ? MarglyColors.emeraldDark
                                    : MarglyColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MarglyColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  allowed
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: allowed ? MarglyColors.emeraldDark : const Color(0xFFCBD5E1),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
