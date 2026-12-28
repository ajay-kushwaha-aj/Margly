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

    // Immediately alert mechanic whenever the driver cancels an active/accepted job.
    ref.listen<AsyncValue<JobCancellationEvent>>(
      partnerJobCancellationStreamProvider,
      (_, next) {
        final ev = next.valueOrNull;
        if (ev != null) {
          ref.read(incomingSosProvider.notifier).state = null;
          ref.read(cancelledJobAlertProvider.notifier).state = ev;
        }
      },
    );

    // Live Supabase Realtime incoming SOS alert (respects Online & Busy Lock!).
    ref.listen<AsyncValue<BreakdownJob?>>(
      partnerIncomingSosStreamProvider,
      (_, next) {
        final incoming = next.valueOrNull;
        if (incoming == null) {
          ref.read(incomingSosProvider.notifier).state = null;
          return;
        }
        final isOnline = ref.read(partnerOnlineProvider);
        final busy = ref.read(activePartnerJobProvider).valueOrNull != null;
        if (isOnline && !busy) {
          ref.read(incomingSosProvider.notifier).state = incoming;
        }
      },
    );

    final isPro = ref.watch(partnerIsProProvider);
    final kycOk = ref.watch(partnerKycVerifiedProvider);
    final user = ref.watch(partnerUserProvider);
    final body = switch (tab) {
      0 => activeJob != null
          ? _PartnerActiveJobView(job: activeJob)
          : const _PartnerDashboardHome(),
      1 => const _PartnerEarningsView(),
      2 => const _PartnerProSubscriptionView(),
      _ => MarglySettingsProfileScreen(
          userName: user.name,
          phone: user.phone,
          userId: user.id,
          roleLabel: 'Mechanic Partner',
          isVerified: kycOk,
          isProOrFleet: isPro,
          isPartner: true,
          language: lang,
          emergencyContacts: ref.watch(partnerEmergencyContactsProvider),
          onEmergencyContactsChanged: (updated) =>
              ref.read(partnerEmergencyContactsProvider.notifier).state = updated,
          appliedReferralCode: ref.watch(partnerAppliedReferralProvider),
          onReferralCodeApplied: (code) =>
              ref.read(partnerAppliedReferralProvider.notifier).state = code,
          onLanguageChanged: (l) => ref.read(partnerLanguageProvider.notifier).state = l,
          onNameUpdated: (name) {
            ref.read(partnerUserProvider.notifier).state = AppUser(
              id: user.id,
              role: user.role,
              name: name,
              phone: user.phone,
              isKycVerified: user.isKycVerified,
              hasActiveFleetPlan: isPro,
              fleetName: user.fleetName,
            );
            if (MarglySupabase.isLive) {
              MarglySupabase.updateUserName(name);
            }
          },
          onSubscriptionChanged: (active) {
            ref.read(partnerIsProProvider.notifier).state = active;
          },
          recentWork: ref
              .read(partnerRepositoryProvider)
              .getPartnerLedger()
              .take(4)
              .map(
                (e) => MarglyRecentWorkItem(
                  jobCode: e.jobCode,
                  title: e.title,
                  subtitle: '${e.dateLabel} • ${e.paymentMode.toUpperCase()}',
                  amountLabel: '₹${e.netInr}',
                  statusLabel: e.isSettled ? 'SETTLED' : 'DUE',
                ),
              )
              .toList(),
          onLogout: () async {
            await MarglySupabase.signOut();
            ref.read(partnerStageProvider.notifier).state = PartnerStage.login;
          },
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

    return MarglyDoubleBackExit(
      language: lang,
      onInterceptBack: () {
        final history = ref.read(partnerTabHistoryProvider);
        final popped = MarglyTabHistory.pop(history);
        if (popped != null) {
          ref.read(partnerTabHistoryProvider.notifier).state = popped.$1;
          ref.read(partnerTabProvider.notifier).state = popped.$2;
          return true;
        }
        return false;
      },
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: MarglyColors.midnightSlate,
        titleSpacing: 14,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Image.asset(
                'assets/images/margly_logo_horizontal_white.png',
                height: 26,
                fit: BoxFit.contain,
                semanticLabel: s.t('partner_app_name'),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
              decoration: BoxDecoration(
                color: MarglyColors.emerald,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'PARTNER',
                style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.4),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.t('nhai_helpline'),
            onPressed: () => ExternalLauncher.callNhaiHelpline(),
            icon: const Icon(Icons.phone_in_talk, color: Color(0xFFFCA5A5)),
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
          if (!MarglySupabase.isLive) MockModeBanner(text: s.t('mock_banner')),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: MarglyFloatingPillNavBar(
        currentIndex: tab,
        onTap: (i) {
          final history = ref.read(partnerTabHistoryProvider);
          ref.read(partnerTabHistoryProvider.notifier).state =
              MarglyTabHistory.push(history, i);
          ref.read(partnerTabProvider.notifier).state = i;
        },
        items: [
          MarglyPillNavItem(
            icon: Icons.radar_outlined,
            selectedIcon: Icons.radar_rounded,
            label: lang == AppLanguage.hi ? 'ड्यूटी' : 'Duty',
            activeColor: MarglyColors.emeraldDark,
          ),
          MarglyPillNavItem(
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet_rounded,
            label: lang == AppLanguage.hi ? 'कमाई' : 'Earnings',
            activeColor: MarglyColors.royalBlue,
          ),
          const MarglyPillNavItem(
            icon: Icons.workspace_premium_outlined,
            selectedIcon: Icons.workspace_premium_rounded,
            label: 'Pro ₹399',
            activeColor: MarglyColors.highwayOrange,
          ),
          MarglyPillNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: lang == AppLanguage.hi ? 'प्रोफ़ाइल' : 'Profile',
            activeColor: MarglyColors.emeraldDark,
          ),
        ],
      ),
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
    final user = ref.watch(partnerUserProvider);
    final earnings = ref.read(partnerRepositoryProvider).getPartnerEarnings();
    final lastCancelled = ref.watch(lastCancelledJobProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          children: [
            if (lastCancelled != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: MarglyColors.dangerTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: MarglyColors.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cancel_outlined, color: MarglyColors.danger, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi
                                ? 'हाल ही में रद्द: ${lastCancelled.jobCode}'
                                : 'Recently cancelled: ${lastCancelled.jobCode}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.danger,
                            ),
                          ),
                          Text(
                            '${lastCancelled.truckRegistration} • ${lastCancelled.reason}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: MarglyColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: MarglyColors.textMuted),
                      onPressed: () =>
                          ref.read(lastCancelledJobProvider.notifier).state = null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Clean Giant Duty Toggle Hero Card
            MarglyPressScale(
              pressedScale: 0.98,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isOnline ? MarglyColors.emeraldDark : MarglyColors.slateSurface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        isOnline ? Icons.sensors_rounded : Icons.power_settings_new_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOnline
                                ? (isHi ? 'ड्यूटी चालू है' : 'You are ONLINE')
                                : (isHi ? 'ड्यूटी बंद है' : 'You are OFFLINE'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isPro
                                ? (isHi ? '45 km दायरा • 5% कमीशन' : '45 km radius • 5% comm.')
                                : (isHi ? '25 km दायरा • 10% कमीशन' : '25 km radius • 10% comm.'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: isOnline,
                      activeTrackColor: Colors.white.withValues(alpha: 0.45),
                      onChanged: (v) async {
                        ref.read(partnerOnlineProvider.notifier).state = v;
                        final repo = ref.read(partnerRepositoryProvider);
                        if (repo is SupabaseMarglyRepository) {
                          await repo.setAvailability(v);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                isHi ? 'आज का हिसाब' : 'Today at a glance',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: MarglyColors.textPrimary,
                ),
              ),
            ),

            // Airy 2x2 Visual KPI Grid (no heavy clutter!)
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    icon: Icons.account_balance_wallet_rounded,
                    label: s.t('today_earnings'),
                    value: '₹${earnings.todayInr}',
                    color: MarglyColors.emeraldDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    icon: Icons.task_alt_rounded,
                    label: s.t('jobs_completed'),
                    value: '${earnings.completedJobs}',
                    color: MarglyColors.royalBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    icon: Icons.currency_rupee_rounded,
                    label: s.t('commission_due'),
                    value: '₹${earnings.cashCommissionDueInr}',
                    color: MarglyColors.highwayOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    icon: Icons.star_rounded,
                    label: isHi ? 'रेटिंग' : 'Rating',
                    value: '${earnings.ratingAvg} ★',
                    color: const Color(0xFFD97706),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Clean Single Garage & KYC Card
            MarglyPressScale(
              pressedScale: 0.98,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PartnerKycScreen()),
                  ),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (kycVerified ? MarglyColors.emeraldDark : MarglyColors.warning)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      kycVerified ? Icons.verified_user_rounded : Icons.hourglass_top_rounded,
                      color: kycVerified ? MarglyColors.emeraldDark : MarglyColors.warning,
                    ),
                  ),
                  title: Text(
                    kycVerified ? s.t('kyc_verified') : s.t('kyc_pending'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  subtitle: Text(
                    (user.fleetName != null && user.fleetName!.trim().isNotEmpty)
                        ? user.fleetName!
                        : (isHi ? 'वर्कशॉप विवरण जोड़ें' : 'Tap to manage workshop & KYC'),
                    style: const TextStyle(fontSize: 12.2, color: MarglyColors.textSecondary),
                  ),
                  trailing: isPro
                      ? const VerifiedBadge(label: 'PRO', isPro: true)
                      : TextButton(
                          onPressed: () {
                            final history = ref.read(partnerTabHistoryProvider);
                            ref.read(partnerTabHistoryProvider.notifier).state =
                                MarglyTabHistory.push(history, 2);
                            ref.read(partnerTabProvider.notifier).state = 2;
                          },
                          child: const Text('Go Pro', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Subtle Battery Tip Strip (no hard border)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: MarglyColors.warningTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.battery_saver_rounded, color: MarglyColors.warning, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isHi
                          ? 'रात में सायरन के लिए बैटरी "Unrestricted" रखें'
                          : 'Set Battery to "Unrestricted" for loud night SOS alerts',
                      style: const TextStyle(
                        fontSize: 12.6,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            if (!MarglySupabase.isLive)
              SosPrimaryButton(
                label: isHi ? 'डेमो: नया SOS सायरन अलर्ट टेस्ट करें' : 'Demo: Trigger Incoming SOS Siren Alert',
                icon: Icons.notifications_active_rounded,
                color: MarglyColors.highwayOrange,
                onPressed: () {
                  ref.read(incomingSosProvider.notifier).state = MockMarglyRepository.sampleIncomingSosJob();
                },
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isOnline ? MarglyColors.emeraldTint : MarglyColors.pearlCanvas,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      isOnline ? Icons.radar_rounded : Icons.pause_circle_outline_rounded,
                      color: isOnline ? MarglyColors.emeraldDark : MarglyColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isOnline
                            ? (isHi
                                ? 'लाइव SOS अलर्ट सक्रिय — नए हाईवे अनुरोध की प्रतीक्षा'
                                : 'Live SOS listener active — waiting for highway requests')
                            : (isHi
                                ? 'नए SOS अलर्ट पाने के लिए ड्यूटी चालू करें'
                                : 'Turn Duty ON to receive live SOS alerts'),
                        style: TextStyle(
                          fontSize: 12.6,
                          fontWeight: FontWeight.w700,
                          color: isOnline ? MarglyColors.emeraldDark : MarglyColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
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
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: MarglyColors.pearlCanvas,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Image.asset(
                            'assets/images/issue_${job.issue.code}.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.build_rounded,
                              color: MarglyColors.highwayOrange,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${job.jobCode} • ${job.truckRegistration}', style: const TextStyle(fontWeight: FontWeight.w800, color: MarglyColors.royalBlue)),
                              const SizedBox(height: 2),
                              Text('${job.truckType.label} — ${job.issue.label(isHi)}', style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                              Text('${job.landmarkText} (${job.highwayDirection})', style: const TextStyle(color: MarglyColors.textSecondary, fontSize: 12.8)),
                              if (job.vehicleColorOption != null || job.hasVehiclePhoto)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if (job.vehicleColorOption != null)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: Color(job.vehicleColorOption!.colorHex),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: job.vehicleColorOption == VehicleColorOption.white
                                                      ? const Color(0xFF94A3B8)
                                                      : Colors.black.withValues(alpha: 0.16),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isHi
                                                  ? 'रंग: ${job.vehicleColorOption!.label(true)}'
                                                  : 'Color: ${job.vehicleColorOption!.label(false)}',
                                              style: const TextStyle(
                                                fontSize: 11.6,
                                                fontWeight: FontWeight.w700,
                                                color: MarglyColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (job.hasVehiclePhoto)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.photo_camera_rounded, size: 13, color: MarglyColors.emeraldDark),
                                            const SizedBox(width: 3),
                                            Text(
                                              isHi ? 'फ़ोटो उपलब्ध' : 'Photo attached',
                                              style: const TextStyle(
                                                fontSize: 11.6,
                                                fontWeight: FontWeight.w700,
                                                color: MarglyColors.emeraldDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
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
                            child: ElevatedButton.icon(
                              onPressed: () => ExternalLauncher.openGoogleMapsDirections(destLat: job.pickupLat, destLng: job.pickupLng),
                              icon: const Icon(Icons.navigation, size: 18),
                              label: Text(s.t('navigate')),
                              style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.royalBlue, foregroundColor: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: MarglyPressScale(
                            pressedScale: 0.96,
                            child: ElevatedButton.icon(
                              onPressed: () => ExternalLauncher.callPhone(job.driverPhone),
                              icon: const Icon(Icons.call, size: 18),
                              label: Text(s.t('call_now')),
                              style: ElevatedButton.styleFrom(backgroundColor: MarglyColors.emeraldDark, foregroundColor: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        MarglyPressScale(
                          pressedScale: 0.94,
                          child: IconButton.filled(
                            tooltip: 'WhatsApp',
                            onPressed: () => ExternalLauncher.openWhatsApp(
                              phone: job.driverPhone,
                              message: isHi
                                  ? 'नमस्ते, मैं Margly मैकेनिक हूँ और आपकी लोकेशन पर आ रहा हूँ (${job.jobCode})।'
                                  : 'Hi, I am your Margly mechanic heading to your location (${job.jobCode}).',
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const MarglyWhatsAppIcon(size: 21),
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

            // Demo button to preview Driver Cancellation Alert immediately inside Partner app
            if (job.status == JobStatus.accepted ||
                job.status == JobStatus.arrived ||
                job.status == JobStatus.quoteSubmitted ||
                job.status == JobStatus.quoteApproved) ...[
              const SizedBox(height: 14),
              MarglyPressScale(
                pressedScale: 0.97,
                child: OutlinedButton.icon(
                  onPressed: () => repo.cancelJob(
                    job.id,
                    reason: isHi
                        ? 'गलती से SOS भेजा गया'
                        : 'Sent SOS by mistake',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MarglyColors.danger,
                    side: const BorderSide(color: MarglyColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: Text(
                    isHi
                        ? 'डेमो: ड्राइवर ने रिक्वेस्ट रद्द किया →'
                        : 'Demo: Simulate Driver Cancelled Request →',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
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
  void _openLedgerDetail(LedgerEntry e, bool isHi) {
    final modeLabel = switch (e.paymentMode.toLowerCase()) {
      'upi' => 'UPI',
      'cash' => isHi ? 'नकद (Cash)' : 'Cash',
      'razorpay_route' => 'Razorpay Route',
      _ => e.paymentMode.toUpperCase(),
    };

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.jobCode,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: MarglyColors.royalBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e.title,
                        style: const TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: e.isSettled
                        ? MarglyColors.emeraldTint
                        : MarglyColors.orangeTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    e.isSettled
                        ? (isHi ? 'सेटल्ड ✓' : 'SETTLED')
                        : (isHi ? 'कमीशन बकाया' : 'CASH DUE'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: e.isSettled
                          ? MarglyColors.emeraldDark
                          : MarglyColors.highwayOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${e.dateLabel} • $modeLabel',
              style: const TextStyle(
                fontSize: 12.6,
                color: MarglyColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // Financial Breakdown Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MarglyColors.pearlCanvas,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  TransparentFareRow(
                    label: isHi ? 'कुल बिल राशि (Gross)' : 'Gross job amount',
                    value: '₹${e.grossInr}',
                  ),
                  TransparentFareRow(
                    label: isHi ? 'भुगतान माध्यम' : 'Payment mode',
                    value: modeLabel,
                  ),
                  TransparentFareRow(
                    label: isHi ? 'Margly कमीशन (0% पार्ट्स पर)' : 'Platform commission',
                    value: '-₹${e.commissionInr}',
                    valueColor: MarglyColors.danger,
                  ),
                  const Divider(height: 20, color: Color(0xFFE2E8F0)),
                  TransparentFareRow(
                    label: isHi ? 'आपकी नेट कमाई' : 'Your net earning',
                    value: '₹${e.netInr}',
                    bold: true,
                    valueColor: MarglyColors.emeraldDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Settlement Info Note
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: e.isSettled
                    ? const Color(0xFFF0FDF4)
                    : MarglyColors.orangeTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    e.isSettled
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded,
                    size: 18,
                    color: e.isSettled
                        ? MarglyColors.emeraldDark
                        : MarglyColors.highwayOrange,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e.isSettled
                          ? (isHi
                              ? 'इस जॉब का पूरा हिसाब सेटल्ड हो चुका है।'
                              : 'This job payout & commission are fully settled.')
                          : (isHi
                              ? 'यह कैश जॉब थी — ₹${e.commissionInr} प्लेटफ़ॉर्म कमीशन अभी बकाया है।'
                              : 'Collected in cash — ₹${e.commissionInr} platform commission is due.'),
                      style: TextStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w700,
                        color: e.isSettled
                            ? MarglyColors.emeraldDark
                            : const Color(0xFF9A3412),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SosPrimaryButton(
              label: isHi ? 'ठीक है' : 'Close',
              icon: Icons.check_rounded,
              color: MarglyColors.royalBlue,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _openCashCommissionDueSheet(
    List<LedgerEntry> ledger,
    int totalDue,
    MarglyRepository repo,
    bool isHi,
  ) {
    final dueJobs = ledger.where((e) => !e.isSettled).toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.money_off_rounded, color: MarglyColors.highwayOrange, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isHi ? 'कैश कमीशन बकाया विवरण' : 'Cash Commission Due Details',
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '₹$totalDue',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: MarglyColors.highwayOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              dueJobs.isEmpty
                  ? (isHi
                      ? 'कोई बकाया कैश कमीशन नहीं है — सब सेटल्ड है!'
                      : 'All cash commissions are settled!')
                  : (isHi
                      ? '${dueJobs.length} कैश जॉब्स का कमीशन बकाया है (अधिकतम सीमा: ₹1,000)'
                      : '${dueJobs.length} cash job(s) with pending commission (pause limit: ₹1,000)'),
              style: const TextStyle(fontSize: 12.4, color: MarglyColors.textMuted),
            ),
            const SizedBox(height: 14),
            if (dueJobs.isNotEmpty) ...[
              ...dueJobs.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: MarglyColors.orangeTint,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(
                          '${e.jobCode} · ${e.title}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.6),
                        ),
                        subtitle: Text(
                          '${e.dateLabel} • ${isHi ? "कैश लिया" : "Cash"} ₹${e.grossInr}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${e.commissionInr}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: MarglyColors.highwayOrange,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              isHi ? 'देय' : 'Due',
                              style: const TextStyle(fontSize: 10.5, color: MarglyColors.textMuted),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          _openLedgerDetail(e, isHi);
                        },
                      ),
                    ),
                  )),
              const SizedBox(height: 14),
              SosPrimaryButton(
                label: isHi
                    ? 'अभी UPI से ₹$totalDue जमा करें'
                    : 'Pay ₹$totalDue via UPI now',
                icon: Icons.qr_code_2_rounded,
                color: MarglyColors.emeraldDark,
                onPressed: () async {
                  await repo.payCommissionDue();
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isHi
                              ? '₹$totalDue का पूरा कैश कमीशन सेटल्ड हो गया!'
                              : 'All ₹$totalDue cash commission dues settled!',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ] else
              SosPrimaryButton(
                label: isHi ? 'ठीक है' : 'Done',
                icon: Icons.check_rounded,
                color: MarglyColors.emeraldDark,
                onPressed: () => Navigator.pop(ctx),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = ref.watch(partnerLanguageProvider) == AppLanguage.hi;
    final repo = ref.read(partnerRepositoryProvider);
    final earnings = repo.getPartnerEarnings();
    final ledger = repo.getPartnerLedger();
    final bars = repo.getWeeklyEarningsBars();
    final maxBar = bars.map((b) => b.amountInr).reduce((a, b) => a > b ? a : b);
    final isPro = ref.watch(partnerIsProProvider);
    final dueCount = ledger.where((e) => !e.isSettled).length;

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

            // Tappable Cash Commission Due Card -> opens exact pending jobs breakdown!
            MarglyPressScale(
              pressedScale: 0.98,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openCashCommissionDueSheet(
                    ledger,
                    earnings.cashCommissionDueInr,
                    repo,
                    isHi,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MarglyColors.highwayOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.money_off, color: MarglyColors.highwayOrange),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Cash Commission Due', style: TextStyle(fontWeight: FontWeight.w800)),
                              Text(
                                earnings.cashCommissionDueInr == 0
                                    ? (isHi ? 'सभी बकाया जमा हैं ✓' : 'All dues settled ✓')
                                    : (isHi
                                        ? '$dueCount जॉब्स का बकाया · विवरण देखने हेतु टैप करें'
                                        : '$dueCount job(s) due · Tap to see breakdown'),
                                style: const TextStyle(fontSize: 12, color: MarglyColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${earnings.cashCommissionDueInr}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: MarglyColors.highwayOrange,
                              ),
                            ),
                            if (earnings.cashCommissionDueInr > 0)
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => _openCashCommissionDueSheet(
                                  ledger,
                                  earnings.cashCommissionDueInr,
                                  repo,
                                  isHi,
                                ),
                                child: Text(
                                  isHi ? 'देखें / भरें' : 'View / Pay',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Job-by-job payout ledger', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                Text(
                  isHi ? 'विवरण हेतु टैप करें' : 'Tap for details',
                  style: const TextStyle(fontSize: 11.5, color: MarglyColors.textMuted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...ledger.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MarglyPressScale(
                    pressedScale: 0.985,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => _openLedgerDetail(e, isHi),
                        title: Text('${e.jobCode} · ${e.title}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                        subtitle: Text('${e.dateLabel} • ${e.paymentMode.toUpperCase()} • Comm. -₹${e.commissionInr}', style: const TextStyle(fontSize: 12)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('₹${e.netInr}', style: const TextStyle(fontWeight: FontWeight.w900, color: MarglyColors.emeraldDark, fontSize: 15)),
                                Text(
                                  e.isSettled ? 'Settled' : 'Cash due',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: e.isSettled ? FontWeight.w500 : FontWeight.w800,
                                    color: e.isSettled ? MarglyColors.textMuted : MarglyColors.highwayOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded, size: 18, color: MarglyColors.textMuted),
                          ],
                        ),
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
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.96,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: MarglyColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.2,
                  color: MarglyColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
