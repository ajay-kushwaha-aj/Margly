import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/partner_providers.dart';
import 'partner_kyc_screen.dart';

class PartnerShell extends ConsumerWidget {
  const PartnerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(partnerTabProvider);
    final lang = ref.watch(partnerLanguageProvider);
    final s = MarglyStrings(lang);
    final activeJob = ref.watch(activePartnerJobProvider).valueOrNull;

    final isPro = ref.watch(partnerIsProProvider);
    final kycOk = ref.watch(partnerKycVerifiedProvider);
    final body = switch (tab) {
      0 => activeJob != null
          ? _PartnerActiveJobView(job: activeJob)
          : const _PartnerDashboardHome(),
      1 => const _PartnerEarningsView(),
      2 => const _PartnerProSubscriptionView(),
      _ => MarglySettingsProfileScreen(
          userName: 'Rajesh Sharma',
          phone: '+919811223344',
          roleLabel: 'Mechanic Partner',
          isVerified: kycOk,
          isProOrFleet: isPro,
          language: lang,
          onLanguageChanged: (l) => ref.read(partnerLanguageProvider.notifier).state = l,
          onNameUpdated: (_) {},
          onLogout: () => ref.read(partnerStageProvider.notifier).state = PartnerStage.splash,
          extraTopCard: Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined, color: MarglyColors.emeraldDark),
              title: Text(lang == AppLanguage.hi ? 'KYC एवं गैराज दस्तावेज़ प्रबंधित करें' : 'Manage KYC & Garage Documents', style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PartnerKycScreen()),
              ),
            ),
          ),
        ),
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: MarglyColors.midnightSlate,
        title: Row(
          children: [
            Image.asset('assets/images/margly_emblem_white.png', height: 26),
            const SizedBox(width: 8),
            Text(s.t('partner_app_name'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, size: 20, color: Color(0xFFCBD5E1)),
            onPressed: () => ref.read(partnerStageProvider.notifier).state = PartnerStage.splash,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: LanguageTogglePill(
              current: lang,
              onToggle: () => ref.read(partnerLanguageProvider.notifier).state =
                  lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          MockModeBanner(text: s.t('mock_banner')),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => ref.read(partnerTabProvider.notifier).state = i,
        backgroundColor: Colors.white,
        indicatorColor: MarglyColors.emeraldTint,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.radar_outlined),
            selectedIcon: const Icon(Icons.radar, color: MarglyColors.emeraldDark),
            label: lang == AppLanguage.hi ? 'ड्यूटी' : 'Duty',
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet, color: MarglyColors.royalBlue),
            label: lang == AppLanguage.hi ? 'कमाई' : 'Earnings',
          ),
          NavigationDestination(
            icon: const Icon(Icons.workspace_premium_outlined),
            selectedIcon: const Icon(Icons.workspace_premium, color: MarglyColors.highwayOrange),
            label: 'Pro ₹399',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person, color: MarglyColors.emeraldDark),
            label: lang == AppLanguage.hi ? 'प्रोफ़ाइल' : 'Profile',
          ),
        ],
      ),
    );
  }
}

class _PartnerDashboardHome extends ConsumerWidget {
  const _PartnerDashboardHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(partnerLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final isOnline = ref.watch(partnerOnlineProvider);
    final isPro = ref.watch(partnerIsProProvider);
    final kycVerified = ref.watch(partnerKycVerifiedProvider);
    final earnings = ref.read(partnerRepositoryProvider).getPartnerEarnings();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: isOnline ? MarglyColors.emeraldDark : MarglyColors.slateSurface,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(isOnline ? Icons.sensors : Icons.power_settings_new, color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOnline ? s.t('online_status') : s.t('offline_status'),
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isPro ? 'Priority Radius: 45 km • 5% Comm.' : 'Standard Radius: 25 km • 10% Comm.',
                            style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: isOnline,
                      activeTrackColor: Colors.white.withValues(alpha: 0.45),
                      onChanged: (v) => ref.read(partnerOnlineProvider.notifier).state = v,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PartnerKycScreen()),
                ),
                leading: Icon(
                  kycVerified ? Icons.verified_user : Icons.hourglass_top,
                  color: kycVerified ? MarglyColors.emeraldDark : MarglyColors.warning,
                ),
                title: Text(kycVerified ? s.t('kyc_verified') : s.t('kyc_pending'), style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Sharma Highway Truck Care • NH-48 Neemrana (Tap to manage KYC)'),
                trailing: isPro
                    ? const VerifiedBadge(label: 'PRO', isPro: true)
                    : TextButton(onPressed: () => ref.read(partnerTabProvider.notifier).state = 2, child: const Text('Go Pro')),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _KpiTile(label: s.t('today_earnings'), value: '₹${earnings.todayInr}', color: MarglyColors.emeraldDark)),
                const SizedBox(width: 10),
                Expanded(child: _KpiTile(label: s.t('jobs_completed'), value: '${earnings.completedJobs}', color: MarglyColors.royalBlue)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _KpiTile(label: s.t('commission_due'), value: '₹${earnings.cashCommissionDueInr}', color: MarglyColors.highwayOrange)),
                const SizedBox(width: 10),
                Expanded(child: _KpiTile(label: 'Rating', value: '${earnings.ratingAvg} ★', color: const Color(0xFFD97706))),
              ],
            ),
            const SizedBox(height: 12),
            // Locked-screen Battery Optimization Reminder
            Card(
              color: MarglyColors.warningTint,
              child: ListTile(
                leading: const Icon(Icons.battery_saver, color: MarglyColors.warning),
                title: Text(
                  isHi ? 'लॉक-स्क्रीन SOS अलर्ट के लिए बैटरी "Unrestricted" रखें' : 'Set Battery to "Unrestricted" for locked-screen SOS',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  isHi ? 'ताकि फ़ोन लॉक होने पर भी सायरन तुरंत बजे।' : 'Ensures loud siren wakes your screen reliably at night.',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SosPrimaryButton(
              label: isHi ? 'डेमो: नया SOS सायरन अलर्ट टेस्ट करें' : 'Demo: Trigger Incoming SOS Siren Alert',
              icon: Icons.notifications_active,
              color: MarglyColors.highwayOrange,
              onPressed: () {
                ref.read(incomingSosProvider.notifier).state = MockMarglyRepository.sampleIncomingSosJob();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PartnerActiveJobView extends ConsumerStatefulWidget {
  final BreakdownJob job;
  const _PartnerActiveJobView({required this.job});

  @override
  ConsumerState<_PartnerActiveJobView> createState() => _PartnerActiveJobViewState();
}

class _PartnerActiveJobViewState extends ConsumerState<_PartnerActiveJobView> {
  final _startOtpCtrl = TextEditingController();
  final _endOtpCtrl = TextEditingController();
  final _itemTitleCtrl = TextEditingController();
  final _itemPriceCtrl = TextEditingController();
  QuoteItemType _newItemType = QuoteItemType.parts;
  String? _otpMsg;
  int _driverRating = 5;

  final List<QuoteItem> _quoteItems = [
    const QuoteItem(type: QuoteItemType.parts, title: 'Air Brake Chamber Seal', unitPrice: 850),
    const QuoteItem(type: QuoteItemType.labour, title: 'On-Site Brake Overhaul', unitPrice: 550),
  ];

  @override
  void dispose() {
    _startOtpCtrl.dispose();
    _endOtpCtrl.dispose();
    _itemTitleCtrl.dispose();
    _itemPriceCtrl.dispose();
    super.dispose();
  }

  void _addLineItem() {
    final title = _itemTitleCtrl.text.trim();
    final price = int.tryParse(_itemPriceCtrl.text.trim()) ?? 0;
    if (title.isEmpty || price <= 0) return;
    setState(() {
      _quoteItems.add(QuoteItem(type: _newItemType, title: title, unitPrice: price));
      _itemTitleCtrl.clear();
      _itemPriceCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(partnerLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final s = MarglyStrings(lang);
    final isPro = ref.watch(partnerIsProProvider);
    final repo = ref.read(partnerRepositoryProvider);
    final job = widget.job;

    final partsTotal = _quoteItems.where((i) => i.type == QuoteItemType.parts).fold<int>(0, (sum, i) => sum + i.lineTotal);
    final labourTotal = _quoteItems.where((i) => i.type == QuoteItemType.labour).fold<int>(0, (sum, i) => sum + i.lineTotal);
    final preview = repo.pricing.summarizeQuote(
      partsTotal: partsTotal,
      labourTotal: labourTotal,
      inspectionFee: job.inspectionFee,
      emergencyFee: job.emergencyFee,
      isProMechanic: isPro,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${job.jobCode} • ${job.truckRegistration}', style: const TextStyle(fontWeight: FontWeight.w800, color: MarglyColors.royalBlue)),
                    const SizedBox(height: 4),
                    Text('${job.truckType.label} — ${job.issue.label(isHi)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    Text('${job.landmarkText} (${job.highwayDirection})', style: const TextStyle(color: MarglyColors.textSecondary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => ExternalLauncher.openGoogleMapsDirections(destLat: job.pickupLat, destLng: job.pickupLng),
                            icon: const Icon(Icons.navigation),
                            label: Text(s.t('navigate')),
                            style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.royalBlue, foregroundColor: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => ExternalLauncher.callPhone(job.driverPhone),
                            icon: const Icon(Icons.call),
                            label: Text(s.t('call_now')),
                            style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.emeraldDark, foregroundColor: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (job.status == JobStatus.accepted)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('verify_start_otp'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _startOtpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: const InputDecoration(labelText: '4-digit Start OTP (Demo: 4821)', counterText: ''),
                      ),
                      if (_otpMsg != null) ...[
                        const SizedBox(height: 6),
                        Text(_otpMsg!, style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w700)),
                      ],
                      const SizedBox(height: 12),
                      SosPrimaryButton(
                        label: s.t('arrived_btn'),
                        icon: Icons.where_to_vote,
                        color: MarglyColors.emeraldDark,
                        onPressed: () async {
                          final ok = await repo.verifyStartOtp(job.id, _startOtpCtrl.text);
                          if (!ok) setState(() => _otpMsg = s.t('invalid_otp'));
                        },
                      ),
                    ],
                  ),
                ),
              ),

            if (job.status == JobStatus.arrived)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('submit_quote'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      // Itemized Line Items List
                      ..._quoteItems.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Chip(
                            label: Text(item.type == QuoteItemType.parts ? 'PART' : 'LABOUR', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                            backgroundColor: item.type == QuoteItemType.parts ? MarglyColors.emeraldTint : MarglyColors.orangeTint,
                          ),
                          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('₹${item.lineTotal}', style: const TextStyle(fontWeight: FontWeight.w800)),
                              IconButton(
                                icon: const Icon(Icons.close, size: 16),
                                onPressed: () => setState(() => _quoteItems.removeAt(idx)),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 16),
                      Row(
                        children: [
                          DropdownButton<QuoteItemType>(
                            value: _newItemType,
                            items: const [
                              DropdownMenuItem(value: QuoteItemType.parts, child: Text('Part')),
                              DropdownMenuItem(value: QuoteItemType.labour, child: Text('Labour')),
                            ],
                            onChanged: (v) => setState(() => _newItemType = v ?? _newItemType),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _itemTitleCtrl,
                              decoration: const InputDecoration(hintText: 'Item name', contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 78,
                            child: TextField(
                              controller: _itemPriceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: '₹', contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                            ),
                          ),
                          IconButton(
                            onPressed: _addLineItem,
                            icon: const Icon(Icons.add_circle, color: MarglyColors.royalBlue),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      TransparentFareRow(label: s.t('parts_total'), value: '₹${preview.partsTotal}'),
                      TransparentFareRow(label: s.t('labour_total'), value: '₹${preview.labourTotal}'),
                      TransparentFareRow(label: s.t('inspection_fee'), value: '₹${preview.inspectionFee}'),
                      TransparentFareRow(label: s.t('emergency_fee'), value: '₹${preview.emergencyFee}'),
                      TransparentFareRow(
                        label: '${s.t('platform_comm')} (${preview.commissionRatePct}% on labour+insp)',
                        value: '-₹${preview.commissionAmount}',
                        valueColor: MarglyColors.danger,
                      ),
                      TransparentFareRow(
                        label: s.t('net_earning'),
                        value: '₹${preview.mechanicNetPayout}',
                        bold: true,
                        valueColor: MarglyColors.emeraldDark,
                      ),
                      const SizedBox(height: 12),
                      SosPrimaryButton(
                        label: s.t('submit_quote'),
                        icon: Icons.send_rounded,
                        color: MarglyColors.royalBlue,
                        onPressed: _quoteItems.isEmpty
                            ? null
                            : () async {
                                await repo.submitQuote(job.id, List.of(_quoteItems), isPro: isPro);
                              },
                      ),
                    ],
                  ),
                ),
              ),

            if (job.status == JobStatus.quoteSubmitted)
              Card(
                color: MarglyColors.orangeTint,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.hourglass_top, color: MarglyColors.highwayOrange, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        isHi ? 'ड्राइवर / फ़्लीट मालिक द्वारा कोट अप्रूवल की प्रतीक्षा' : 'Waiting for driver / fleet owner quote approval',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 12),
                      SosPrimaryButton(
                        label: isHi ? 'डेमो: ड्राइवर ने कोट अप्रूव किया →' : 'Demo: Driver Approved Quote →',
                        icon: Icons.check_circle_outline,
                        color: MarglyColors.emeraldDark,
                        onPressed: () => repo.respondQuote(job.id, approve: true),
                      ),
                    ],
                  ),
                ),
              ),

            if (job.status == JobStatus.quoteApproved)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('verify_end_otp'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _endOtpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: const InputDecoration(labelText: '4-digit End OTP (Demo: 7394)', counterText: ''),
                      ),
                      const SizedBox(height: 12),
                      SosPrimaryButton(
                        label: s.t('verify_end_otp'),
                        icon: Icons.task_alt,
                        color: MarglyColors.emeraldDark,
                        onPressed: () async {
                          final ok = await repo.verifyEndOtp(job.id, _endOtpCtrl.text);
                          if (!ok) setState(() => _otpMsg = s.t('invalid_otp'));
                        },
                      ),
                    ],
                  ),
                ),
              ),

            if (job.status == JobStatus.completed)
              Card(
                color: MarglyColors.emeraldTint,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.celebration, color: MarglyColors.emeraldDark, size: 44),
                      const SizedBox(height: 8),
                      Text(
                        isHi ? 'काम पूरा हुआ! नेट कमाई: ₹${job.totalAmount - job.commissionAmount}' : 'Job Completed! Net Earning: ₹${job.totalAmount - job.commissionAmount}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: MarglyColors.emeraldDark),
                      ),
                      const SizedBox(height: 10),
                      Text(isHi ? 'ड्राइवर को रेट करें' : 'Rate driver', style: const TextStyle(fontWeight: FontWeight.w700)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          final star = i + 1;
                          return IconButton(
                            icon: Icon(star <= _driverRating ? Icons.star : Icons.star_border, color: const Color(0xFFF59E0B)),
                            onPressed: () => setState(() => _driverRating = star),
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      SosPrimaryButton(
                        label: isHi ? 'अगले SOS के लिए तैयार' : 'Ready for Next SOS',
                        icon: Icons.radar,
                        color: MarglyColors.royalBlue,
                        onPressed: () => repo.cancelJob(job.id),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PartnerEarningsView extends ConsumerStatefulWidget {
  const _PartnerEarningsView();

  @override
  ConsumerState<_PartnerEarningsView> createState() => _PartnerEarningsViewState();
}

class _PartnerEarningsViewState extends ConsumerState<_PartnerEarningsView> {
  @override
  Widget build(BuildContext context) {
    final repo = ref.read(partnerRepositoryProvider);
    final earnings = repo.getPartnerEarnings();
    final ledger = repo.getPartnerLedger();
    final bars = repo.getWeeklyEarningsBars();
    final maxBar = bars.map((b) => b.amountInr).reduce((a, b) => a > b ? a : b);
    final isPro = ref.watch(partnerIsProProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: MarglyColors.royalBlue,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly Net Earnings', style: TextStyle(color: Color(0xFFCBD5E1))),
                    const SizedBox(height: 4),
                    Text('₹${earnings.weekInr}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    Text(
                      'Acceptance Rate: ${earnings.acceptanceRatePct}%  •  Tier: ${isPro ? "PRO (5%)" : "FREE (10%)"}',
                      style: const TextStyle(color: MarglyColors.emerald, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 7-Day Earnings Bar Chart (Pure Flutter)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last 7 days earnings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 112,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: bars.map((b) {
                          final factor = maxBar == 0 ? 0.1 : (b.amountInr / maxBar);
                          return Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: 20,
                                      height: 82 * factor,
                                      decoration: BoxDecoration(
                                        color: b.day == 'Today' ? MarglyColors.highwayOrange : MarglyColors.royalBlue,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(b.day, style: const TextStyle(fontSize: 10.5, color: MarglyColors.textMuted)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Cash Commission Due + Pay Button
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.money_off, color: MarglyColors.highwayOrange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cash Commission Due', style: TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            earnings.cashCommissionDueInr == 0 ? 'All dues settled ✓' : 'Alert pause threshold: ₹1,000',
                            style: const TextStyle(fontSize: 12, color: MarglyColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('₹${earnings.cashCommissionDueInr}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MarglyColors.highwayOrange)),
                        if (earnings.cashCommissionDueInr > 0)
                          TextButton(
                            onPressed: () async {
                              await repo.payCommissionDue();
                              setState(() {});
                            },
                            child: const Text('Pay UPI now'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text('Job-by-job payout ledger', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
            const SizedBox(height: 8),
            ...ledger.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      title: Text('${e.jobCode} · ${e.title}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                      subtitle: Text('${e.dateLabel} • ${e.paymentMode.toUpperCase()} • Comm. -₹${e.commissionInr}', style: const TextStyle(fontSize: 12)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('₹${e.netInr}', style: const TextStyle(fontWeight: FontWeight.w900, color: MarglyColors.emeraldDark, fontSize: 15)),
                          Text(e.isSettled ? 'Settled' : 'Cash due', style: const TextStyle(fontSize: 10.5, color: MarglyColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _PartnerProSubscriptionView extends ConsumerWidget {
  const _PartnerProSubscriptionView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(partnerIsProProvider);
    final repo = ref.read(partnerRepositoryProvider);
    final s = MarglyStrings(ref.watch(partnerLanguageProvider));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('free_plan'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('• 10% commission on labour + inspection\n• 0% commission on spare parts\n• Standard 25 km radius alerts'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: MarglyColors.midnightSlate,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VerifiedBadge(label: 'BEST VALUE', isPro: true),
                    const SizedBox(height: 10),
                    Text(s.t('pro_plan'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    const Text(
                      '✓ Only 5% commission (save 50% on every job!)\n✓ Verified PRO Badge on Driver app\n✓ Priority Wave 1 dispatch (45 km radius)\n✓ Monthly earnings & GST summary',
                      style: TextStyle(color: Color(0xFFE2E8F0), height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    SosPrimaryButton(
                      label: isPro ? 'PRO Active ✓' : s.t('upgrade_pro'),
                      icon: Icons.workspace_premium,
                      color: isPro ? MarglyColors.emeraldDark : MarglyColors.highwayOrange,
                      onPressed: isPro
                          ? null
                          : () async {
                              await repo.upgradePartnerToPro();
                              ref.read(partnerIsProProvider.notifier).state = true;
                            },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _KpiTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: MarglyColors.textMuted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }
}
