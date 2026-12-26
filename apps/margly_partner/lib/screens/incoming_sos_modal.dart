import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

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
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remaining <= 1) {
        t.cancel();
        ref.read(incomingSosProvider.notifier).state = null;
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          s.t('incoming_sos'),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.6),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  job.truckType.label,
                                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: MarglyColors.danger,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    job.priority == JobPriority.emergency ? 'EMERGENCY SOS' : 'STANDARD',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              job.issue.label(isHi),
                              style: const TextStyle(color: MarglyColors.highwayOrange, fontSize: 19, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            Text(job.landmarkText, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 14.5)),
                            Text('Side: ${job.highwayDirection}', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                            const SizedBox(height: 12),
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
                      await repo.acceptIncomingJob(job, isPro: isPro);
                      ref.read(incomingSosProvider.notifier).state = null;
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _timer?.cancel();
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
