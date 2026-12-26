import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.all(16),
          children: [
            // Status Header Card
            if (job.status == JobStatus.searching || job.status == JobStatus.dispatching)
              _SearchingCard(job: job, s: s, isHi: isHi, onCancel: () => repo.cancelJob(job.id)),

            if (job.mechanic != null && job.status != JobStatus.searching && job.status != JobStatus.dispatching) ...[
              _MechanicAcceptedCard(job: job, s: s, isHi: isHi),
              const SizedBox(height: 12),

              // Transparent Fee Breakdown
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHi ? 'पारदर्शी खर्च विवरण' : 'Transparent Cost Breakdown',
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      TransparentFareRow(label: s.t('inspection_fee'), value: '₹${job.inspectionFee}'),
                      TransparentFareRow(
                        label: s.t('emergency_fee'),
                        value: '₹${job.emergencyFee}',
                        valueColor: job.emergencyFee == 0 ? MarglyColors.emeraldDark : MarglyColors.highwayOrange,
                      ),
                      if (job.quote != null) ...[
                        TransparentFareRow(label: s.t('parts_total'), value: '₹${job.quote!.partsTotal}'),
                        TransparentFareRow(label: s.t('labour_total'), value: '₹${job.quote!.labourTotal}'),
                      ],
                      const Divider(),
                      TransparentFareRow(label: s.t('total_payable'), value: '₹${job.totalAmount}', bold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // OTP Cards
              if (job.status == JobStatus.accepted) ...[
                OtpDisplayCard(title: s.t('start_otp_title'), otp: job.startOtp, accent: MarglyColors.royalBlue),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await repo.verifyStartOtp(job.id, job.startOtp);
                    await repo.submitQuote(
                      job.id,
                      const [
                        QuoteItem(type: QuoteItemType.parts, title: 'Air Brake Chamber Seal', unitPrice: 850),
                        QuoteItem(type: QuoteItemType.labour, title: 'Highway Brake Overhaul', unitPrice: 550),
                      ],
                      isPro: true,
                      notes: 'Valve seal leaked — genuine Tata spare used',
                    );
                  },
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(isHi ? 'डेमो: मैकेनिक पहुँचा और कोट भेजा →' : 'Demo: Simulate Mechanic Arrival & Quote →'),
                ),
              ],

              // Quote Approval Card
              if (job.status == JobStatus.quoteSubmitted && job.quote != null) ...[
                Card(
                  color: MarglyColors.orangeTint,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('quote_title'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        ...job.quote!.items.map((item) => TransparentFareRow(
                              label: '${item.type == QuoteItemType.parts ? '[Part]' : '[Labour]'} ${item.title}',
                              value: '₹${item.lineTotal}',
                            )),
                        const Divider(),
                        TransparentFareRow(label: s.t('total_payable'), value: '₹${job.quote!.grandTotal}', bold: true),
                        const SizedBox(height: 12),
                        SosPrimaryButton(
                          label: s.t('approve_quote'),
                          icon: Icons.check_circle,
                          color: MarglyColors.emeraldDark,
                          onPressed: () => repo.respondQuote(job.id, approve: true),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () => repo.respondQuote(job.id, approve: false),
                            child: Text(s.t('reject_quote'), style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // End OTP
              if (job.status == JobStatus.quoteApproved) ...[
                OtpDisplayCard(title: s.t('end_otp_title'), otp: job.endOtp, accent: MarglyColors.emeraldDark),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => repo.verifyEndOtp(job.id, job.endOtp),
                  icon: const Icon(Icons.task_alt),
                  label: Text(isHi ? 'डेमो: रिपेयर पूरा (End OTP सत्यापित करें) →' : 'Demo: Simulate Repair Done (End OTP) →'),
                ),
              ],

              // Payment Step
              if ((job.status == JobStatus.completed || job.status == JobStatus.inspectionOnly) && !job.isPaid) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHi ? 'भुगतान चुनें — ₹${job.totalAmount}' : 'Complete Payment — ₹${job.totalAmount}',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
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
                          child: OutlinedButton.icon(
                            onPressed: () => repo.markPaid(job.id, 'cash'),
                            icon: const Icon(Icons.payments_outlined),
                            label: Text(s.t('pay_cash')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Rating Step
              if (job.isPaid) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.verified, color: MarglyColors.emerald, size: 42),
                        const SizedBox(height: 6),
                        Text(
                          job.rating == null ? s.t('rate_title') : (isHi ? 'धन्यवाद! इनवॉइस हिस्ट्री में सेव हो गया।' : 'Thank you! Invoice saved in History.'),
                          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                        ),
                        if (job.rating == null) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              return IconButton(
                                icon: Icon(
                                  star <= _selectedRating ? Icons.star : Icons.star_border,
                                  color: const Color(0xFFF59E0B),
                                  size: 34,
                                ),
                                onPressed: () => setState(() => _selectedRating = star),
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          SosPrimaryButton(
                            label: s.t('submit_rating'),
                            icon: Icons.thumb_up_alt_outlined,
                            color: MarglyColors.emeraldDark,
                            onPressed: () => repo.submitRating(job.id, _selectedRating),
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
                  TextButton.icon(
                    onPressed: () {
                      repo.triggerPanicSos(job.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isHi ? 'एडमिन वार-रूम को पैनिक अलर्ट भेज दिया गया!' : 'Panic SOS alert sent to Admin War Room!')),
                      );
                    },
                    icon: const Icon(Icons.warning_amber_rounded, color: MarglyColors.danger),
                    label: Text(s.t('panic_sos'), style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SearchingCard extends StatelessWidget {
  final BreakdownJob job;
  final MarglyStrings s;
  final bool isHi;
  final VoidCallback onCancel;

  const _SearchingCard({required this.job, required this.s, required this.isHi, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final radiusKm = switch (job.currentWave) { 1 => 15, 2 => 35, _ => 60 };
    return Card(
      color: MarglyColors.midnightSlate,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(color: MarglyColors.highwayOrange, strokeWidth: 4),
            const SizedBox(height: 20),
            Text(
              s.t('searching_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(s.t('searching_subtitle'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFCBD5E1))),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _MiniStat(label: s.t('radius_label'), value: '$radiusKm km'),
                _MiniStat(label: s.t('alerted_label'), value: '${job.mechanicsAlerted}'),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => ExternalLauncher.openWhatsApp(
                phone: '9876543210',
                message: 'Truck Breakdown SOS ${job.jobCode}: ${job.landmarkText} ${ExternalLauncher.googleMapsLocationLink(job.pickupLat, job.pickupLng)}',
              ),
              style: OutlinedButton.styleFrom(foregroundColor: MarglyColors.emerald, side: const BorderSide(color: MarglyColors.emerald)),
              icon: const Icon(Icons.chat_outlined),
              label: Text(s.t('whatsapp')),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onCancel,
              child: Text(s.t('cancel_request'), style: const TextStyle(color: Color(0xFFFCA5A5), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MechanicAcceptedCard extends StatelessWidget {
  final BreakdownJob job;
  final MarglyStrings s;
  final bool isHi;

  const _MechanicAcceptedCard({required this.job, required this.s, required this.isHi});

  @override
  Widget build(BuildContext context) {
    final m = job.mechanic!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: MarglyColors.emeraldTint, borderRadius: BorderRadius.circular(999)),
                  child: Text(s.t('accepted_title'), style: const TextStyle(color: MarglyColors.emeraldDark, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                const Spacer(),
                Text(job.jobCode, style: const TextStyle(fontWeight: FontWeight.w700, color: MarglyColors.textMuted)),
              ],
            ),
            const SizedBox(height: 12),
            // Live Moving Route Map Card (Truck <-> Mechanic)
            Container(
              height: 124,
              width: double.infinity,
              decoration: BoxDecoration(
                color: MarglyColors.midnightSlate,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MarglyColors.royalBlue),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _LiveRoutePainter())),
                  Positioned(
                    left: 26,
                    bottom: 22,
                    child: _RoutePin(
                      icon: Icons.build_rounded,
                      color: MarglyColors.emerald,
                      label: m.name.split(' ').first,
                    ),
                  ),
                  const Positioned(
                    right: 26,
                    top: 20,
                    child: _RoutePin(
                      icon: Icons.local_shipping,
                      color: MarglyColors.highwayOrange,
                      label: 'Your Truck',
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'LIVE • ${m.distanceKm} km away (${m.etaMinutes} min ETA)',
                        style: const TextStyle(color: MarglyColors.emerald, fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: MarglyColors.royalBlue,
                  child: Text(m.name[0], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      Text(m.shopName, style: const TextStyle(color: MarglyColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 4),
                      VerifiedBadge(label: s.t('verified'), isPro: m.isPro),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFFF59E0B)),
                        Text('${m.rating}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      ],
                    ),
                    Text('${m.totalJobs} jobs', style: const TextStyle(fontSize: 11.5, color: MarglyColors.textMuted)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: MarglyColors.pearlCanvas, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _DarkStat(label: s.t('distance_label'), value: '${m.distanceKm} km'),
                  _DarkStat(label: s.t('eta_label'), value: '${m.etaMinutes} min'),
                  _DarkStat(label: 'Mobile', value: m.phone.substring(m.phone.length - 10)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => ExternalLauncher.callPhone(m.phone),
                    icon: const Icon(Icons.call),
                    label: Text(s.t('call_now')),
                    style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.royalBlue, foregroundColor: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => ExternalLauncher.openWhatsApp(
                      phone: m.phone,
                      message: 'Margly SOS ${job.jobCode}: Truck ${job.truckRegistration} at ${job.landmarkText} (${job.highwayDirection}). Location: ${ExternalLauncher.googleMapsLocationLink(job.pickupLat, job.pickupLng)}',
                    ),
                    icon: const Icon(Icons.chat),
                    label: Text(s.t('whatsapp')),
                    style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.emeraldDark, foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Shareable Live Link: https://margly.in/track/${job.trackingToken}')),
                ),
                icon: const Icon(Icons.share_location_outlined, size: 18),
                label: Text(s.t('share_tracking')),
              ),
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
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: MarglyColors.highwayOrange, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
      ],
    );
  }
}

class _DarkStat extends StatelessWidget {
  final String label;
  final String value;
  const _DarkStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: MarglyColors.royalBlue, fontSize: 14.5, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: MarglyColors.textMuted, fontSize: 11.5)),
      ],
    );
  }
}

class _RoutePin extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _RoutePin({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
          child: Icon(icon, color: Colors.white, size: 14),
        ),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _LiveRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final route = Paint()
      ..color = MarglyColors.highwayOrange
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(46, size.height - 40)
      ..quadraticBezierTo(size.width * 0.48, size.height * 0.18, size.width - 46, 36);
    canvas.drawPath(path, route);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
