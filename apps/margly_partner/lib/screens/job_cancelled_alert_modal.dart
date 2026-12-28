import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../services/partner_siren_service.dart';
import '../state/partner_providers.dart';

/// Full-screen high-visibility alert shown on Partner App immediately when
/// the driver cancels an accepted SOS job.
class JobCancelledAlertModal extends ConsumerStatefulWidget {
  final JobCancellationEvent event;
  const JobCancelledAlertModal({super.key, required this.event});

  @override
  ConsumerState<JobCancelledAlertModal> createState() =>
      _JobCancelledAlertModalState();
}

class _JobCancelledAlertModalState
    extends ConsumerState<JobCancelledAlertModal> {
  @override
  void initState() {
    super.initState();
    PartnerSirenService.stop();
    HapticFeedback.heavyImpact();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(partnerLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final ev = widget.event;

    return Scaffold(
      backgroundColor: MarglyColors.midnightSlate,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Cancelled Alert Badge
                  Center(
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MarglyColors.danger.withValues(alpha: 0.16),
                        border: Border.all(
                          color: MarglyColors.danger,
                          width: 2.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.cancel_rounded,
                        color: Color(0xFFFCA5A5),
                        size: 46,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isHi
                        ? 'ड्राइवर ने रिक्वेस्ट रद्द कर दी है'
                        : 'Request Cancelled by Driver',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isHi
                        ? 'अब इस जॉब पर जाने की आवश्यकता नहीं है।'
                        : 'You do not need to head to this location anymore.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Clean Job & Reason Details Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: MarglyColors.slateSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: MarglyColors.danger.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ev.jobCode,
                              style: const TextStyle(
                                color: Color(0xFFFCA5A5),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              _formatTime(ev.cancelledAt),
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${ev.truckRegistration} • ${ev.issue.label(isHi)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isHi
                              ? 'ड्राइवर: ${ev.driverName}'
                              : 'Driver: ${ev.driverName}',
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 13,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(
                            height: 1,
                            color: MarglyColors.slateBorder,
                          ),
                        ),
                        Text(
                          isHi ? 'रद्द करने का कारण' : 'CANCELLATION REASON',
                          style: const TextStyle(
                            fontSize: 10.6,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: MarglyColors.danger.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: Color(0xFFFCA5A5),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ev.reason,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Reassurance strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: MarglyColors.emerald.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: MarglyColors.emerald,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isHi
                                ? 'आपकी ड्यूटी फिर से चालू है — अगला SOS अलर्ट जल्द मिलेगा।'
                                : 'You are back online — ready for the next SOS alert.',
                            style: const TextStyle(
                              color: Color(0xFFA7F3D0),
                              fontSize: 12.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  SosPrimaryButton(
                    label: isHi
                        ? 'ठीक है, ड्यूटी पर वापस जाएँ'
                        : 'Got it, back to duty',
                    icon: Icons.radar_rounded,
                    color: MarglyColors.emeraldDark,
                    onPressed: () {
                      ref.read(lastCancelledJobProvider.notifier).state = ev;
                      ref.read(cancelledJobAlertProvider.notifier).state = null;
                      ref.read(partnerTabProvider.notifier).state = 0;
                    },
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
