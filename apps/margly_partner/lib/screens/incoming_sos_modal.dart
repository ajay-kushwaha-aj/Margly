import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../services/partner_siren_service.dart';
import '../state/partner_providers.dart';

/// High-urgency dark modal designed to wake over locked Android screen on SOS alert.
/// Includes a live 45-second countdown timer and interactive voice-note playback preview.
class IncomingSosModal extends ConsumerStatefulWidget {
  final BreakdownJob job;
  const IncomingSosModal({super.key, required this.job});

  @override
  ConsumerState<IncomingSosModal> createState() => _IncomingSosModalState();
}

class _IncomingSosModalState extends ConsumerState<IncomingSosModal> {
  static const int _initialSeconds = 45;
  int _remaining = _initialSeconds;
  bool _playingVoice = false;
  bool _sirenMuted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    PartnerSirenService.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remaining <= 1) {
        t.cancel();
        PartnerSirenService.stop();
        ref.read(incomingSosProvider.notifier).state = null;
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    PartnerSirenService.stop();
    super.dispose();
  }

  void _toggleSirenMute() {
    setState(() => _sirenMuted = !_sirenMuted);
    if (_sirenMuted) {
      PartnerSirenService.stop();
    } else {
      PartnerSirenService.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(partnerLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final isPro = ref.watch(partnerIsProProvider);
    final repo = ref.read(partnerRepositoryProvider);
    final job = widget.job;

    return Scaffold(
      backgroundColor: MarglyColors.midnightSlate,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: MarglyColors.highwayOrange,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 36),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.notifications_active, color: Colors.white, size: 22),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  s.t('incoming_sos'),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: _sirenMuted ? 'Unmute siren' : 'Mute siren',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          icon: Icon(
                            _sirenMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: _toggleSirenMute,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 45s Countdown Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isHi ? 'स्वीकार करने का समय' : 'Respond before alert expires',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_remaining}s',
                        style: TextStyle(
                          color: _remaining <= 10 ? MarglyColors.danger : MarglyColors.emerald,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _remaining / _initialSeconds,
                      minHeight: 6,
                      backgroundColor: MarglyColors.slateSurface,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _remaining <= 10 ? MarglyColors.danger : MarglyColors.highwayOrange,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: MarglyColors.slateSurface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: MarglyColors.highwayOrange.withValues(alpha: 0.55), width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: MarglyColors.midnightSlate,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Image.asset(
                                    'assets/images/issue_${job.issue.code}.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.build_rounded,
                                      color: MarglyColors.highwayOrange,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        job.truckType.label,
                                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        job.issue.label(isHi),
                                        style: const TextStyle(color: MarglyColors.highwayOrange, fontSize: 18, fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: MarglyColors.danger,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          job.priority == JobPriority.emergency ? 'EMERGENCY SOS' : 'STANDARD',
                                          style: const TextStyle(color: Colors.white, fontSize: 10.2, fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(job.landmarkText, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 14.5)),
                            Text('Side: ${job.highwayDirection}', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                            const SizedBox(height: 12),
                            if (job.vehicleColorOption != null || job.hasVehiclePhoto) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (job.vehicleColorOption != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: MarglyColors.midnightSlate,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 11,
                                            height: 11,
                                            decoration: BoxDecoration(
                                              color: Color(job.vehicleColorOption!.colorHex),
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white54),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            isHi
                                                ? 'रंग: ${job.vehicleColorOption!.label(true)}'
                                                : 'Color: ${job.vehicleColorOption!.label(false)}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (job.hasVehiclePhoto)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: MarglyColors.emerald.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.photo_camera_rounded, size: 13, color: MarglyColors.emerald),
                                          const SizedBox(width: 5),
                                          Text(
                                            isHi ? 'गाड़ी का फ़ोटो उपलब्ध' : 'Vehicle photo attached',
                                            style: const TextStyle(
                                              color: MarglyColors.emerald,
                                              fontSize: 11.8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                            ],
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (job.hasVoiceNote)
                                  ActionChip(
                                    avatar: Icon(_playingVoice ? Icons.pause_circle : Icons.play_circle, size: 18, color: MarglyColors.emerald),
                                    label: Text(_playingVoice ? 'Playing (0:18)...' : 'Play Voice Note'),
                                    backgroundColor: MarglyColors.midnightSlate,
                                    onPressed: () => setState(() => _playingVoice = !_playingVoice),
                                  ),
                                if (job.photoCount > 0)
                                  Chip(
                                    avatar: const Icon(Icons.photo, size: 16, color: MarglyColors.highwayOrange),
                                    label: Text('${job.photoCount} Photos'),
                                    backgroundColor: MarglyColors.midnightSlate,
                                  ),
                              ],
                            ),
                            const Divider(color: MarglyColors.slateBorder, height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _DarkAlertMetric(label: s.t('distance_label'), value: '6.2 km'),
                                _DarkAlertMetric(label: 'Inspection', value: '₹${job.inspectionFee}'),
                                _DarkAlertMetric(label: s.t('est_payout'), value: '₹${job.totalAmount}+'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SosPrimaryButton(
                    label: s.t('accept_job'),
                    icon: Icons.check_circle_rounded,
                    color: MarglyColors.emeraldDark,
                    onPressed: () async {
                      _timer?.cancel();
                      unawaited(PartnerSirenService.stop());
                      try {
                        await repo.acceptIncomingJob(job, isPro: isPro);
                        if (!mounted) return;
                        ref.read(incomingSosProvider.notifier).state = null;
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e is StateError
                                  ? e.message
                                  : (isHi
                                      ? 'यह जॉब किसी अन्य मैकेनिक ने स्वीकार कर ली है।'
                                      : 'Job already accepted by another mechanic.'),
                            ),
                            backgroundColor: MarglyColors.danger,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        ref.read(incomingSosProvider.notifier).state = null;
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _timer?.cancel();
                        PartnerSirenService.stop();
                        ref.read(incomingSosProvider.notifier).state = null;
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFCA5A5),
                        side: const BorderSide(color: MarglyColors.danger, width: 1.5),
                      ),
                      icon: const Icon(Icons.close_rounded),
                      label: Text(s.t('decline_job'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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

class _DarkAlertMetric extends StatelessWidget {
  final String label;
  final String value;
  const _DarkAlertMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: MarglyColors.emerald, fontSize: 19, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
      ],
    );
  }
}
