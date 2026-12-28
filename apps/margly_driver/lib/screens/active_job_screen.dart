import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

class ActiveJobScreen extends ConsumerStatefulWidget {
  final BreakdownJob job;
  const ActiveJobScreen({super.key, required this.job});

  @override
  ConsumerState<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends ConsumerState<ActiveJobScreen> {
  int _selectedRating = 5;

  Future<void> _showCancelReasonSheet(
    BuildContext context,
    BreakdownJob job,
    bool isHi,
    MarglyRepository repo,
  ) async {
    final reasonsHi = [
      'गलती से SOS भेजा गया',
      'गाड़ी अब ठीक हो गई है',
      'दूसरी मदद मिल गई है',
      'मैकेनिक को बहुत समय लग रहा है',
    ];
    final reasonsEn = [
      'Sent SOS by mistake',
      'Issue got resolved',
      'Got help from elsewhere',
      'Mechanic ETA is too long',
    ];
    final reasons = isHi ? reasonsHi : reasonsEn;
    String selected = reasons.first;

    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHi ? 'SOS रिक्वेस्ट रद्द करें?' : 'Cancel SOS request?',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: MarglyColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isHi
                    ? 'कृपया कारण चुनें ताकि हम मैकेनिक को तुरंत सूचित कर सकें।'
                    : 'Choose a reason so we can notify the assigned mechanic right away.',
                style: const TextStyle(
                  fontSize: 12.6,
                  color: MarglyColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ...reasons.map((r) {
                final isSel = r == selected;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isSel ? MarglyColors.dangerTint : MarglyColors.pearlCanvas,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setLocal(() => selected = r),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Icon(
                              isSel ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                              size: 19,
                              color: isSel ? MarglyColors.danger : MarglyColors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                r,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                  color: MarglyColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isHi ? 'जारी रखें' : 'Keep request'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: MarglyColors.danger,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        isHi ? 'हाँ, रद्द करें' : 'Yes, cancel',
                        style: const TextStyle(fontWeight: FontWeight.w800),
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

    if (confirmed == true) {
      await repo.cancelJob(job.id, reason: selected);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              isHi
                  ? 'SOS रिक्वेस्ट रद्द कर दी गई ($selected)।'
                  : 'SOS request cancelled ($selected).',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final repo = ref.read(driverRepositoryProvider);
    final job = widget.job;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Searching / Dispatching State
            if (job.status == JobStatus.searching ||
                job.status == JobStatus.dispatching)
              _SearchingCard(
                job: job,
                s: s,
                isHi: isHi,
                onCancel: () => repo.cancelJob(job.id),
              ),

            if (job.mechanic != null &&
                job.status != JobStatus.searching &&
                job.status != JobStatus.dispatching) ...[
              // 1. TOP: Status Strip + Prominent Start/End OTP Card (first thing driver needs!)
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: MarglyColors.emeraldTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: MarglyColors.emeraldDark,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.t('accepted_title'),
                          style: const TextStyle(
                            color: MarglyColors.emeraldDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    job.jobCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: MarglyColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Start OTP pinned right at the TOP (compact medium-size hero!)
              if (job.status == JobStatus.accepted) ...[
                _TopOtpHeroCard(
                  title: s.t('start_otp_title'),
                  subtitle: isHi
                      ? 'मैकेनिक के पहुँचने पर ही दें'
                      : 'Share when mechanic arrives',
                  otp: job.startOtp,
                  accent: MarglyColors.royalBlue,
                ),
                const SizedBox(height: 12),
              ],

              // End OTP pinned right at the TOP when repair is approved
              if (job.status == JobStatus.quoteApproved) ...[
                _TopOtpHeroCard(
                  title: s.t('end_otp_title'),
                  subtitle: isHi
                      ? 'रिपेयर जाँचने के बाद ही दें'
                      : 'Share after checking repair',
                  otp: job.endOtp,
                  accent: MarglyColors.emeraldDark,
                ),
                const SizedBox(height: 12),
              ],

              // 2. Quote Approval (when mechanic submits quote, show right near top)
              if (job.status == JobStatus.quoteSubmitted && job.quote != null) ...[
                Material(
                  color: MarglyColors.orangeTint,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('quote_title'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MarglyColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...job.quote!.items.map((item) => TransparentFareRow(
                              label:
                                  '${item.type == QuoteItemType.parts ? '[Part]' : '[Labour]'} ${item.title}',
                              value: '₹${item.lineTotal}',
                            )),
                        const Divider(height: 18),
                        TransparentFareRow(
                          label: s.t('total_payable'),
                          value: '₹${job.quote!.grandTotal}',
                          bold: true,
                        ),
                        const SizedBox(height: 12),
                        SosPrimaryButton(
                          label: s.t('approve_quote'),
                          icon: Icons.check_circle_rounded,
                          color: MarglyColors.emeraldDark,
                          onPressed: () => repo.respondQuote(job.id, approve: true),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () => repo.respondQuote(job.id, approve: false),
                            child: Text(
                              s.t('reject_quote'),
                              style: const TextStyle(
                                color: MarglyColors.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 3. REALISTIC LIVE HIGHWAY TRACKING MAP
              _RealisticLiveHighwayMap(job: job, isHi: isHi),
              const SizedBox(height: 14),

              // 4. CLEAN, ALIGNED MECHANIC DETAILS CARD
              _MechanicDetailsCard(job: job, s: s, isHi: isHi),
              const SizedBox(height: 12),

              // 4b. CRYSTAL-CLEAR SHARE LIVE LOCATION LINK CARD
              _ShareLiveLinkCard(job: job, isHi: isHi),
              const SizedBox(height: 12),

              // 5. TRANSPARENT COST BREAKDOWN (पारदर्शी खर्च विवरण)
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: MarglyColors.royalBlue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              size: 18,
                              color: MarglyColors.royalBlue,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isHi ? 'पारदर्शी खर्च विवरण' : 'Transparent Cost Breakdown',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TransparentFareRow(
                        label: s.t('inspection_fee'),
                        value: '₹${job.inspectionFee}',
                      ),
                      TransparentFareRow(
                        label: s.t('emergency_fee'),
                        value: '₹${job.emergencyFee}',
                        valueColor: job.emergencyFee == 0
                            ? MarglyColors.emeraldDark
                            : MarglyColors.highwayOrange,
                      ),
                      if (job.quote != null) ...[
                        TransparentFareRow(
                          label: s.t('parts_total'),
                          value: '₹${job.quote!.partsTotal}',
                        ),
                        TransparentFareRow(
                          label: s.t('labour_total'),
                          value: '₹${job.quote!.labourTotal}',
                        ),
                      ],
                      const Divider(height: 20, color: Color(0xFFEDF0F5)),
                      TransparentFareRow(
                        label: s.t('total_payable'),
                        value: '₹${job.totalAmount}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),

              // Demo simulation buttons kept neatly below the main sections
              if (job.status == JobStatus.accepted) ...[
                const SizedBox(height: 12),
                MarglyPressScale(
                  pressedScale: 0.97,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await repo.verifyStartOtp(job.id, job.startOtp);
                      await repo.submitQuote(
                        job.id,
                        const [
                          QuoteItem(
                            type: QuoteItemType.parts,
                            title: 'Air Brake Chamber Seal',
                            unitPrice: 850,
                          ),
                          QuoteItem(
                            type: QuoteItemType.labour,
                            title: 'Highway Brake Overhaul',
                            unitPrice: 550,
                          ),
                        ],
                        isPro: true,
                        notes: 'Valve seal leaked — genuine Tata spare used',
                      );
                    },
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(
                      isHi
                          ? 'डेमो: मैकेनिक पहुँचा और कोट भेजा →'
                          : 'Demo: Simulate Mechanic Arrival & Quote →',
                    ),
                  ),
                ),
              ],

              if (job.status == JobStatus.quoteApproved) ...[
                const SizedBox(height: 12),
                MarglyPressScale(
                  pressedScale: 0.97,
                  child: OutlinedButton.icon(
                    onPressed: () => repo.verifyEndOtp(job.id, job.endOtp),
                    icon: const Icon(Icons.task_alt),
                    label: Text(
                      isHi
                          ? 'डेमो: रिपेयर पूरा (End OTP सत्यापित करें) →'
                          : 'Demo: Simulate Repair Done (End OTP) →',
                    ),
                  ),
                ),
              ],

              // Payment Step
              if ((job.status == JobStatus.completed ||
                      job.status == JobStatus.inspectionOnly) &&
                  !job.isPaid) ...[
                const SizedBox(height: 14),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHi
                              ? 'भुगतान चुनें — ₹${job.totalAmount}'
                              : 'Complete Payment — ₹${job.totalAmount}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SosPrimaryButton(
                          label: s.t('pay_upi'),
                          icon: Icons.qr_code_2,
                          color: MarglyColors.royalBlue,
                          onPressed: () => repo.markPaid(job.id, 'upi'),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: MarglyPressScale(
                            pressedScale: 0.97,
                            child: OutlinedButton.icon(
                              onPressed: () => repo.markPaid(job.id, 'cash'),
                              icon: const Icon(Icons.payments_outlined),
                              label: Text(s.t('pay_cash')),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Rating Step
              if (job.isPaid) ...[
                const SizedBox(height: 14),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: MarglyColors.emerald,
                          size: 42,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          job.rating == null
                              ? s.t('rate_title')
                              : (isHi
                                  ? 'धन्यवाद! इनवॉइस हिस्ट्री में सेव हो गया।'
                                  : 'Thank you! Invoice saved in History.'),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (job.rating == null) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              return IconButton(
                                icon: Icon(
                                  star <= _selectedRating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: const Color(0xFFF59E0B),
                                  size: 34,
                                ),
                                onPressed: () =>
                                    setState(() => _selectedRating = star),
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          SosPrimaryButton(
                            label: s.t('submit_rating'),
                            icon: Icons.thumb_up_alt_outlined,
                            color: MarglyColors.emeraldDark,
                            onPressed: () =>
                                repo.submitRating(job.id, _selectedRating),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          SosPrimaryButton(
                            label: isHi ? 'नई SOS रिक्वेस्ट बनाएँ' : 'Back to SOS Home',
                            icon: Icons.home_outlined,
                            color: MarglyColors.royalBlue,
                            onPressed: () => repo.cancelJob(job.id),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MarglyPressScale(
                    pressedScale: 0.95,
                    child: TextButton.icon(
                      onPressed: () {
                        repo.triggerPanicSos(job.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isHi
                                  ? 'एडमिन वार-रूम को पैनिक अलर्ट भेज दिया गया!'
                                  : 'Panic SOS alert sent to Admin War Room!',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.warning_amber_rounded,
                        color: MarglyColors.danger,
                        size: 19,
                      ),
                      label: Text(
                        s.t('panic_sos'),
                        style: const TextStyle(
                          color: MarglyColors.danger,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (job.status == JobStatus.accepted ||
                  job.status == JobStatus.arrived ||
                  job.status == JobStatus.quoteSubmitted ||
                  job.status == JobStatus.quoteApproved) ...[
                const SizedBox(height: 4),
                Center(
                  child: MarglyPressScale(
                    pressedScale: 0.95,
                    child: OutlinedButton.icon(
                      onPressed: () => _showCancelReasonSheet(context, job, isHi, repo),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MarglyColors.textSecondary,
                        side: const BorderSide(color: MarglyColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18, color: MarglyColors.danger),
                      label: Text(
                        isHi ? 'रिक्वेस्ट रद्द करें' : 'Cancel request',
                        style: const TextStyle(
                          color: MarglyColors.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact, medium-size Top OTP Card — grabs attention with crisp contrasting digit tiles
/// while taking roughly half the vertical height of the old banner.
class _TopOtpHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String otp;
  final Color accent;

  const _TopOtpHeroCard({
    required this.title,
    required this.subtitle,
    required this.otp,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.20),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Small full-width header line (never truncates subtitle!)
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white,
                size: 14,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: '  •  $subtitle',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontSize: 11.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Dedicated compact single row with ONLY the 4 OTP digits
          Row(
            children: otp.split('').asMap().entries.map((entry) {
              return Expanded(
                child: Container(
                  height: 40,
                  margin: EdgeInsets.only(left: entry.key == 0 ? 0 : 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: accent,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Realistic, cartographic Google/Apple-Maps-style Live Highway Tracking Map
/// with animated mechanic vehicle moving smoothly along NH-48 toward the stranded truck.
class _RealisticLiveHighwayMap extends StatefulWidget {
  final BreakdownJob job;
  final bool isHi;

  const _RealisticLiveHighwayMap({required this.job, required this.isHi});

  @override
  State<_RealisticLiveHighwayMap> createState() =>
      _RealisticLiveHighwayMapState();
}

class _RealisticLiveHighwayMapState extends State<_RealisticLiveHighwayMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _driveCtrl;

  @override
  void initState() {
    super.initState();
    _driveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _driveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.job.mechanic!;
    final isHi = widget.isHi;

    return Container(
      height: 224,
      decoration: BoxDecoration(
        color: const Color(0xFFEFECE6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MarglyColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Cartographic Map + Animated Route Progress
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _driveCtrl,
              builder: (context, _) {
                final progress = Curves.easeInOutCubic.transform(
                  (_driveCtrl.value * 0.72 + 0.14).clamp(0.0, 0.90),
                );
                return CustomPaint(
                  painter: _RealisticHighwayMapPainter(
                    progress: progress,
                    pulsePhase: _driveCtrl.value,
                    truckLabel: isHi ? 'आपका ट्रक' : 'Your Truck',
                    mechanicLabel: m.name.split(' ').first,
                  ),
                );
              },
            ),
          ),

          // Top Floating Live ETA Pill
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: MarglyColors.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    isHi
                        ? 'लाइव • ${m.distanceKm} km • ${m.etaMinutes} मिनट दूर'
                        : 'LIVE • ${m.distanceKm} km • ${m.etaMinutes} min ETA',
                    style: const TextStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w800,
                      color: MarglyColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top-Right NH-48 Highway Shield
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD54F),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF0F172A), width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'NH-48',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),

          // Bottom-Left Landmark & Scale Strip
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: MarglyColors.textPrimary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    '2 km',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: MarglyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom-Right Floating Open Google Maps Button
          Positioned(
            bottom: 10,
            right: 10,
            child: MarglyPressScale(
              pressedScale: 0.94,
              child: Material(
                color: MarglyColors.royalBlue,
                borderRadius: BorderRadius.circular(999),
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.28),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => ExternalLauncher.openGoogleMapsDirections(
                    destLat: widget.job.pickupLat,
                    destLng: widget.job.pickupLng,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.navigation_rounded, color: Colors.white, size: 15),
                        const SizedBox(width: 5),
                        Text(
                          isHi ? 'Google Maps' : 'Open Maps',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RealisticHighwayMapPainter extends CustomPainter {
  final double progress;
  final double pulsePhase;
  final String truckLabel;
  final String mechanicLabel;

  const _RealisticHighwayMapPainter({
    required this.progress,
    required this.pulsePhase,
    required this.truckLabel,
    required this.mechanicLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Subtle park / rural green blocks
    final parkPaint = Paint()..color = const Color(0xFFDCEBD4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.14, w * 0.28, h * 0.34),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.50, w * 0.32, h * 0.36),
        const Radius.circular(22),
      ),
      parkPaint,
    );

    // 2. Subtle water / canal ribbon
    final riverPath = Path()
      ..moveTo(w * 0.18, h)
      ..cubicTo(w * 0.28, h * 0.62, w * 0.54, h * 0.78, w * 0.66, 0);
    canvas.drawPath(
      riverPath,
      Paint()
        ..color = const Color(0xFFC7DCF0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // 3. Secondary local road grid (authentic street map feel)
    final minorCasing = Paint()
      ..color = const Color(0xFFDAD5CB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    final minorFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final roads = <Path>[
      Path()
        ..moveTo(0, h * 0.34)
        ..quadraticBezierTo(w * 0.40, h * 0.28, w, h * 0.42),
      Path()
        ..moveTo(w * 0.34, 0)
        ..lineTo(w * 0.44, h),
      Path()
        ..moveTo(w * 0.76, 0)
        ..quadraticBezierTo(w * 0.70, h * 0.5, w * 0.80, h),
      Path()
        ..moveTo(0, h * 0.78)
        ..quadraticBezierTo(w * 0.5, h * 0.82, w, h * 0.64),
    ];

    for (final r in roads) {
      canvas.drawPath(r, minorCasing);
      canvas.drawPath(r, minorFill);
    }

    // 4. Tiny map landmark labels
    _drawMapLabel(canvas, Offset(w * 0.09, h * 0.24), 'Industrial Area');
    _drawMapLabel(canvas, Offset(w * 0.68, h * 0.62), 'Neemrana');
    _drawMapLabel(canvas, Offset(w * 0.41, h * 0.42), 'Flyover KM 122');

    // 5. Main NH-48 Highway Route Path
    final routePath = Path()
      ..moveTo(w * 0.14, h * 0.76)
      ..cubicTo(
        w * 0.34,
        h * 0.72,
        w * 0.44,
        h * 0.22,
        w * 0.82,
        h * 0.28,
      );

    // Wide asphalt highway casing
    canvas.drawPath(
      routePath,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      routePath,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );

    // Active blue route remaining + completed orange trail
    final metrics = routePath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final PathMetric metric = metrics.first;
    final totalLen = metric.length;

    // Remaining route ahead of mechanic
    final aheadPath = metric.extractPath(totalLen * progress, totalLen);
    canvas.drawPath(
      aheadPath,
      Paint()
        ..color = MarglyColors.royalBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );

    // Completed trail behind mechanic
    final donePath = metric.extractPath(0, totalLen * progress);
    canvas.drawPath(
      donePath,
      Paint()
        ..color = MarglyColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Start (Garage) dot
    final startPos = metric.getTangentForOffset(0)?.position ?? Offset(w * 0.14, h * 0.76);
    canvas.drawCircle(startPos, 5.5, Paint()..color = Colors.white);
    canvas.drawCircle(startPos, 3.8, Paint()..color = MarglyColors.emeraldDark);

    // Stranded Truck Destination Pin with pulsing beacon
    final destPos =
        metric.getTangentForOffset(totalLen)?.position ?? Offset(w * 0.82, h * 0.28);
    final pulseRadius = 14 + 14 * pulsePhase;
    canvas.drawCircle(
      destPos,
      pulseRadius,
      Paint()
        ..color = MarglyColors.highwayOrange.withValues(alpha: (1 - pulsePhase) * 0.35),
    );
    _drawPinBadge(
      canvas,
      destPos,
      MarglyColors.highwayOrange,
      Icons.local_shipping_rounded,
      truckLabel,
      labelBelow: true,
    );

    // Animated Moving Mechanic Pin along highway!
    final mechPos = metric.getTangentForOffset(totalLen * progress)?.position ?? startPos;
    canvas.drawCircle(
      mechPos,
      19,
      Paint()..color = MarglyColors.emerald.withValues(alpha: 0.22),
    );
    _drawPinBadge(
      canvas,
      mechPos,
      MarglyColors.emeraldDark,
      Icons.build_rounded,
      mechanicLabel,
      labelBelow: false,
    );
  }

  void _drawMapLabel(Canvas canvas, Offset pos, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF78716C),
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  void _drawPinBadge(
    Canvas canvas,
    Offset center,
    Color color,
    IconData icon,
    String label, {
    required bool labelBelow,
  }) {
    // Drop shadow
    canvas.drawCircle(
      center.translate(0, 2.5),
      13.5,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    // White ring + colored core
    canvas.drawCircle(center, 13.5, Paint()..color = Colors.white);
    canvas.drawCircle(center, 10.8, Paint()..color = color);

    // Draw crisp icon inside pin
    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 12,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    iconPainter.paint(
      canvas,
      center - Offset(iconPainter.width / 2, iconPainter.height / 2),
    );

    // Floating crisp pill label
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 9.8,
          fontWeight: FontWeight.w800,
          color: MarglyColors.textPrimary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pillW = tp.width + 12;
    final pillH = tp.height + 5;
    final pillY = labelBelow ? center.dy + 17 : center.dy - 17 - pillH;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx - pillW / 2, pillY, pillW, pillH),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      rect.shift(const Offset(0, 1.5)),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    canvas.drawRRect(rect, Paint()..color = Colors.white);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, pillY + 2.5));
  }

  @override
  bool shouldRepaint(covariant _RealisticHighwayMapPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulsePhase != pulsePhase;
}

class _SearchingCard extends StatefulWidget {
  final BreakdownJob job;
  final MarglyStrings s;
  final bool isHi;
  final VoidCallback onCancel;

  const _SearchingCard({
    required this.job,
    required this.s,
    required this.isHi,
    required this.onCancel,
  });

  @override
  State<_SearchingCard> createState() => _SearchingCardState();
}

class _SearchingCardState extends State<_SearchingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarCtrl;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final isHi = widget.isHi;
    final s = widget.s;
    final radiusKm = switch (job.currentWave) { 1 => 15, 2 => 35, _ => 60 };
    final alerted = job.mechanicsAlerted > 0 ? job.mechanicsAlerted : 5;
    final nearbyAvailable = alerted + 3; // Realistic online pool in radius

    final notifiedShops = [
      (
        name: 'Sharma Highway Truck Care',
        dist: '6.2 km',
        status: isHi ? 'देखा गया' : 'Viewed',
        viewed: true,
      ),
      (
        name: 'Yadav Diesel & Brake Works',
        dist: '8.9 km',
        status: isHi ? 'अलर्ट भेजा गया' : 'Alert sent',
        viewed: false,
      ),
      (
        name: 'Jaipur Roadways Garage',
        dist: '11.4 km',
        status: isHi ? 'अलर्ट भेजा गया' : 'Alert sent',
        viewed: false,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1931), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: MarglyColors.highwayOrange.withValues(alpha: 0.28),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: MarglyColors.midnightSlate.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        children: [
          // Top Live Wave Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: MarglyColors.highwayOrange.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: MarglyColors.highwayOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isHi
                          ? 'लाइव • वेव ${job.currentWave} सक्रिय'
                          : 'LIVE • WAVE ${job.currentWave}',
                      style: const TextStyle(
                        color: Color(0xFFFDBA74),
                        fontSize: 10.8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                job.jobCode,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Premium Concentric Radar Animation
          SizedBox(
            width: 148,
            height: 148,
            child: AnimatedBuilder(
              animation: _radarCtrl,
              builder: (_, _) => CustomPaint(
                painter: _SosRadarPainter(progress: _radarCtrl.value),
                child: Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: MarglyColors.highwayOrange,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: MarglyColors.highwayOrange.withValues(alpha: 0.45),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            s.t('searching_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19.5,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isHi
                ? '$nearbyAvailable मैकेनिक आसपास उपलब्ध हैं — $alerted को तुरंत अलर्ट भेजा जा चुका है'
                : '$nearbyAvailable mechanics online nearby — alerted $alerted closest garages',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12.8,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 12),

          // Vehicle + Issue tag pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${job.truckRegistration} • ${job.issue.label(isHi)} • ${job.highwayDirection}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 11.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 3-Column Live Metrics Strip
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: isHi ? 'अलर्ट भेजा गया' : 'Alerted',
                      value: '$alerted',
                      valueColor: MarglyColors.highwayOrange,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: isHi ? 'आसपास उपलब्ध' : 'Available',
                      value: '$nearbyAvailable',
                      valueColor: MarglyColors.emerald,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                  Expanded(
                    child: _MiniStat(
                      label: s.t('radius_label'),
                      value: '$radiusKm km',
                      valueColor: const Color(0xFF93C5FD),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Live Notified Garages Feed
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHi
                      ? 'अलर्ट भेजे गए नज़दीकी मैकेनिक'
                      : 'NEARBY GARAGES NOTIFIED',
                  style: const TextStyle(
                    fontSize: 10.4,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 8),
                ...notifiedShops.asMap().entries.map((entry) {
                  final shop = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(top: entry.key > 0 ? 8 : 0),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: (shop.viewed
                                    ? MarglyColors.emerald
                                    : MarglyColors.highwayOrange)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            shop.viewed
                                ? Icons.visibility_rounded
                                : Icons.notifications_active_rounded,
                            size: 14,
                            color: shop.viewed
                                ? MarglyColors.emerald
                                : MarglyColors.highwayOrange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shop.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.6,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                shop.dist,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (shop.viewed
                                    ? MarglyColors.emerald
                                    : Colors.white)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            shop.status,
                            style: TextStyle(
                              fontSize: 10.2,
                              fontWeight: FontWeight.w700,
                              color: shop.viewed
                                  ? MarglyColors.emerald
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: MarglyPressScale(
                  pressedScale: 0.96,
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => ExternalLauncher.openWhatsApp(
                        phone: '7510066167',
                        message:
                            'Truck Breakdown SOS ${job.jobCode}: ${job.landmarkText} ${ExternalLauncher.googleMapsLocationLink(job.pickupLat, job.pickupLng)}',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MarglyColors.emerald,
                        side: const BorderSide(color: MarglyColors.emerald),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const MarglyWhatsAppIcon(
                        size: 18,
                        color: MarglyColors.emerald,
                      ),
                      label: Text(
                        s.t('whatsapp'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MarglyPressScale(
                  pressedScale: 0.96,
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => ExternalLauncher.callNhaiHelpline(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFCA5A5),
                        side: const BorderSide(color: Color(0xFF7F1D1D)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.phone_in_talk_rounded, size: 17),
                      label: const Text(
                        'NHAI 1033',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(
              Icons.close_rounded,
              size: 17,
              color: Color(0xFFFCA5A5),
            ),
            label: Text(
              s.t('cancel_request'),
              style: const TextStyle(
                color: Color(0xFFFCA5A5),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SosRadarPainter extends CustomPainter {
  final double progress;
  const _SosRadarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    // 3 static faint rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.10);
    for (final f in [0.42, 0.70, 0.96]) {
      canvas.drawCircle(center, maxR * f, ringPaint);
    }

    // 2 expanding pulse rings
    for (var i = 0; i < 2; i++) {
      final p = (progress + i * 0.5) % 1.0;
      final pulsePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = MarglyColors.highwayOrange.withValues(alpha: (1 - p) * 0.55);
      canvas.drawCircle(center, maxR * (0.28 + p * 0.70), pulsePaint);
    }

    // Sweep arc
    final sweepRect = Rect.fromCircle(center: center, radius: maxR * 0.95);
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 0.55,
        colors: [
          Colors.transparent,
          MarglyColors.highwayOrange.withValues(alpha: 0.24),
        ],
        transform: GradientRotation(progress * math.pi * 2),
      ).createShader(sweepRect);
    canvas.drawCircle(center, maxR * 0.95, sweepPaint);

    // Subtle nearby mechanic blips
    final blips = [
      const Offset(0.56, -0.44),
      const Offset(-0.62, -0.18),
      const Offset(0.28, 0.66),
      const Offset(-0.42, 0.52),
      const Offset(0.74, 0.16),
    ];
    for (var i = 0; i < blips.length; i++) {
      final pos = Offset(
        center.dx + blips[i].dx * maxR,
        center.dy + blips[i].dy * maxR,
      );
      final isViewed = i == 0;
      final color = isViewed ? MarglyColors.emerald : const Color(0xFFFDBA74);
      canvas.drawCircle(
        pos,
        7.5,
        Paint()..color = color.withValues(alpha: 0.22),
      );
      canvas.drawCircle(pos, 4.0, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _SosRadarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _MechanicDetailsCard extends StatelessWidget {
  final BreakdownJob job;
  final MarglyStrings s;
  final bool isHi;

  const _MechanicDetailsCard({
    required this.job,
    required this.s,
    required this.isHi,
  });

  @override
  Widget build(BuildContext context) {
    final m = job.mechanic!;
    final phone10 = m.phone.length >= 10
        ? m.phone.substring(m.phone.length - 10)
        : m.phone;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Cleanly aligned Avatar + Name/Shop/Rating Metadata
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: MarglyColors.royalBlue,
                      child: Text(
                        m.name.isNotEmpty ? m.name[0].toUpperCase() : 'M',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (m.isVerified)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 19,
                          height: 19,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: MarglyColors.emeraldDark,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Line 1: Name + compact PRO pill (no crowded wrapping!)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              m.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: MarglyColors.textPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          if (m.isPro) ...[
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: MarglyColors.midnightSlate,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.workspace_premium_rounded,
                                    size: 11,
                                    color: Color(0xFFFBBF24),
                                  ),
                                  SizedBox(width: 2.5),
                                  Text(
                                    'PRO',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFFDE68A),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      // Line 2: Shop Name
                      Text(
                        m.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: MarglyColors.textSecondary,
                          fontSize: 12.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      // Line 3: Calm inline metadata (Rating • Jobs • Verified)
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14.5,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 2.5),
                          Text(
                            '${m.rating}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                          Text(
                            isHi ? ' · ${m.totalJobs} काम' : ' · ${m.totalJobs} jobs',
                            style: const TextStyle(
                              fontSize: 11.6,
                              color: MarglyColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (m.isVerified) ...[
                            const Text(
                              ' · ',
                              style: TextStyle(
                                fontSize: 11.6,
                                color: MarglyColors.textMuted,
                              ),
                            ),
                            Text(
                              isHi ? 'वेरिफ़ाइड' : 'Verified',
                              style: const TextStyle(
                                fontSize: 11.6,
                                fontWeight: FontWeight.w700,
                                color: MarglyColors.emeraldDark,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFFEDF0F5)),
            ),

            // Row 2: Balanced 3-Column Metrics with subtle hairline separators
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _MetricItem(
                      label: s.t('distance_label'),
                      value: '${m.distanceKm} km',
                    ),
                  ),
                  const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFEDF0F5)),
                  Expanded(
                    child: _MetricItem(
                      label: s.t('eta_label'),
                      value: '${m.etaMinutes} min',
                    ),
                  ),
                  const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFEDF0F5)),
                  Expanded(
                    child: _MetricItem(
                      label: isHi ? 'मोबाइल' : 'Mobile',
                      value: phone10,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Row 3: Equal-height crisp Call & WhatsApp buttons
            Row(
              children: [
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => ExternalLauncher.callPhone(m.phone),
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: Text(
                          s.t('call_now'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MarglyColors.royalBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => ExternalLauncher.openWhatsApp(
                          phone: m.phone,
                          message:
                              'Margly SOS ${job.jobCode}: Truck ${job.truckRegistration} at ${job.landmarkText} (${job.highwayDirection}). Location: ${ExternalLauncher.googleMapsLocationLink(job.pickupLat, job.pickupLng)}',
                        ),
                        icon: const MarglyWhatsAppIcon(size: 18, color: Colors.white),
                        label: Text(
                          s.t('whatsapp'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
    );
  }
}

/// Self-explanatory card explaining exactly what the Live Tracking Link does
/// and letting drivers copy or send it straight to family/fleet owner via WhatsApp.
class _ShareLiveLinkCard extends StatelessWidget {
  final BreakdownJob job;
  final bool isHi;

  const _ShareLiveLinkCard({
    required this.job,
    required this.isHi,
  });

  String get _trackingUrl => 'https://margly.in/track/${job.trackingToken}';

  @override
  Widget build(BuildContext context) {
    final m = job.mechanic!;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: MarglyColors.royalBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.share_location_rounded,
                    color: MarglyColors.royalBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi
                            ? 'लाइव लोकेशन लिंक शेयर करें'
                            : 'Share Live Tracking Link',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isHi
                            ? 'परिवार या ट्रक मालिक को भेजें — वे घर बैठे आपका लाइव रास्ता और मैकेनिक की दूरी देख पाएँगे।'
                            : 'Send to family or fleet owner so they can follow your live location & mechanic ETA.',
                        style: const TextStyle(
                          fontSize: 11.8,
                          height: 1.35,
                          color: MarglyColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: SizedBox(
                      height: 40,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: _trackingUrl));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isHi
                                    ? 'लाइव ट्रैकिंग लिंक कॉपी हो गया!'
                                    : 'Live tracking link copied!',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: MarglyColors.royalBlue,
                          side: const BorderSide(color: MarglyColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(
                          isHi ? 'लिंक कॉपी करें' : 'Copy link',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MarglyPressScale(
                    pressedScale: 0.96,
                    child: SizedBox(
                      height: 40,
                      child: FilledButton.icon(
                        onPressed: () => ExternalLauncher.openWhatsApp(
                          phone: '',
                          message: isHi
                              ? 'मेरी गाड़ी (${job.truckRegistration}) का लाइव Margly ट्रैकिंग लिंक देखें — मैकेनिक ${m.name} (${m.etaMinutes} min में पहुँच रहे हैं): $_trackingUrl'
                              : 'Track my vehicle (${job.truckRegistration}) live on Margly — Mechanic ${m.name} ETA ${m.etaMinutes} min: $_trackingUrl',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: MarglyColors.royalBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const MarglyWhatsAppIcon(size: 16, color: Colors.white),
                        label: Text(
                          isHi ? 'लिंक भेजें' : 'Send on WhatsApp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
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
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  const _MiniStat({
    required this.label,
    required this.value,
    this.valueColor = MarglyColors.highwayOrange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 10.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  const _MetricItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: MarglyColors.royalBlue,
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            color: MarglyColors.textMuted,
            fontSize: 11.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
