import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Minimal, premium Subscription Plans & Pricing screen opened from Profile.
/// Displays Fleet Plan (`₹199/truck/mo`) for Drivers/Owners and Pro Plan (`₹399/mo`)
/// for Mechanic Partners with clear pricing breakdown & instant activation toggle.
class MarglySubscriptionScreen extends StatefulWidget {
  final AppLanguage language;
  final bool isPartner;
  final bool isCurrentPlanPaid;
  final ValueChanged<bool> onPlanChanged;

  const MarglySubscriptionScreen({
    super.key,
    required this.language,
    required this.isPartner,
    required this.isCurrentPlanPaid,
    required this.onPlanChanged,
  });

  @override
  State<MarglySubscriptionScreen> createState() =>
      _MarglySubscriptionScreenState();
}

class _MarglySubscriptionScreenState extends State<MarglySubscriptionScreen> {
  late bool _paidActive;
  int _truckCount = 3;

  @override
  void initState() {
    super.initState();
    _paidActive = widget.isCurrentPlanPaid;
  }

  void _togglePlan(bool activatePaid, bool isHi) {
    HapticFeedback.mediumImpact();
    setState(() => _paidActive = activatePaid);
    widget.onPlanChanged(activatePaid);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          activatePaid
              ? (widget.isPartner
                  ? (isHi
                      ? 'Margly Pro (₹399/माह) सक्रिय हो गया! (डेमो)'
                      : 'Margly Pro (₹399/mo) activated! (Demo)')
                  : (isHi
                      ? 'Margly फ़्लीट प्लान ($_truckCount ट्रक • ₹${_truckCount * 199}/माह) सक्रिय! (डेमो)'
                      : 'Margly Fleet Plan ($_truckCount trucks • ₹${_truckCount * 199}/mo) activated! (Demo)'))
              : (isHi
                  ? 'फ़्री / सामान्य प्लान पर स्विच किया गया।'
                  : 'Switched to Free / Standard plan.'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.emeraldDark : MarglyColors.royalBlue;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor:
            widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue,
        title: Text(
          isHi ? 'सब्सक्रिप्शन प्लान' : 'Subscription Plans',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
            children: [
              // Clean Current Plan Status Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: (_paidActive ? MarglyColors.emeraldDark : accent)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _paidActive
                            ? Icons.workspace_premium_rounded
                            : Icons.layers_outlined,
                        color: _paidActive ? MarglyColors.emeraldDark : accent,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi ? 'वर्तमान प्लान' : 'Current plan',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: MarglyColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _paidActive
                                ? (widget.isPartner
                                    ? 'Margly Pro • ₹399/माह'
                                    : (isHi
                                        ? 'Margly फ़्लीट प्लान • ₹199/ट्रक'
                                        : 'Margly Fleet Plan • ₹199/truck'))
                                : (widget.isPartner
                                    ? (isHi ? 'फ़्री पार्टनर • 10% कमीशन' : 'Free Partner • 10% comm.')
                                    : (isHi ? 'स्टैंडर्ड (Pay-Per-Use) • ₹0/माह' : 'Standard (Pay-Per-Use) • ₹0/mo')),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _paidActive
                            ? MarglyColors.emeraldTint
                            : MarglyColors.pearlCanvas,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _paidActive ? 'ACTIVE' : 'FREE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: _paidActive
                              ? MarglyColors.emeraldDark
                              : MarglyColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (widget.isPartner) ...[
                _PlanCard(
                  title: isHi ? 'फ़्री पार्टनर' : 'Free Partner',
                  price: '₹0',
                  period: isHi ? '/ माह' : '/ month',
                  subtitle: isHi ? 'शुरुआत करने के लिए आसान विकल्प' : 'Simple pay-as-you-earn tier',
                  active: !_paidActive,
                  highlight: false,
                  accent: MarglyColors.textSecondary,
                  features: isHi
                      ? const [
                          'लेबर + इंस्पेक्शन पर 10% कमीशन',
                          'स्पेयर पार्ट्स पर 0% कमीशन',
                          '25 km दायरे में SOS अलर्ट',
                          'डिजिटल कमाई लेजर व UPI सेटलमेंट',
                        ]
                      : const [
                          '10% commission on labour + inspection',
                          '0% commission on spare parts',
                          '25 km standard SOS radius',
                          'Digital earnings ledger & UPI settle',
                        ],
                  ctaLabel: !_paidActive
                      ? (isHi ? 'वर्तमान में सक्रिय' : 'Current plan')
                      : (isHi ? 'फ़्री प्लान चुनें' : 'Switch to Free'),
                  onPressed: !_paidActive ? null : () => _togglePlan(false, isHi),
                ),
                const SizedBox(height: 14),
                _PlanCard(
                  badge: isHi ? '50% बचत • बेस्ट वैल्यू' : 'SAVE 50% • BEST VALUE',
                  title: 'Margly Pro',
                  price: '₹399',
                  period: isHi ? '/ माह' : '/ month',
                  subtitle: isHi
                      ? 'सिर्फ़ 2–3 जॉब्स में प्लान की पूरी वसूली!'
                      : 'Pays for itself in just 2–3 jobs a month.',
                  active: _paidActive,
                  highlight: true,
                  accent: MarglyColors.emeraldDark,
                  features: isHi
                      ? const [
                          'सिर्फ़ 5% कमीशन (आधा कमीशन बचाएँ)',
                          'स्पेयर पार्ट्स पर 0% कमीशन',
                          'ड्राइवर ऐप पर Verified PRO बैज',
                          '45 km प्रायोरिटी Wave-1 अलर्ट',
                          'मासिक GST और कमाई समरी',
                        ]
                      : const [
                          'Only 5% commission (save 50% every job)',
                          '0% commission on spare parts',
                          'Verified PRO badge on Driver app',
                          'Priority 45 km Wave-1 dispatch radius',
                          'Monthly GST & earnings summary',
                        ],
                  ctaLabel: _paidActive
                      ? (isHi ? 'PRO सक्रिय है ✓' : 'PRO Active ✓')
                      : (isHi ? '₹399/माह में Pro लें' : 'Upgrade to Pro — ₹399/mo'),
                  onPressed: _paidActive ? null : () => _togglePlan(true, isHi),
                ),
              ] else ...[
                _PlanCard(
                  title: isHi ? 'स्टैंडर्ड (Pay-Per-Use)' : 'Standard (Pay-Per-Use)',
                  price: '₹0',
                  period: isHi ? '/ माह' : '/ month',
                  subtitle: isHi ? 'जब ट्रक ख़राब हो तभी भुगतान करें' : 'Pay only when you need roadside help',
                  active: !_paidActive,
                  highlight: false,
                  accent: MarglyColors.royalBlue,
                  features: isHi
                      ? const [
                          '₹300 बेस इंस्पेक्शन चार्ज',
                          '₹299 इमरजेंसी / रात (10 PM–6 AM) चार्ज',
                          'स्पेयर पार्ट्स पर 0% कमीशन',
                          'Start/End OTP व A4 GST इनवॉइस',
                        ]
                      : const [
                          '₹300 base inspection fee',
                          '₹299 emergency / night surge (22:00–06:00)',
                          '0% commission on spare parts',
                          'Dual OTP safety & A4 GST invoices',
                        ],
                  ctaLabel: !_paidActive
                      ? (isHi ? 'वर्तमान में सक्रिय' : 'Current plan')
                      : (isHi ? 'स्टैंडर्ड चुनें' : 'Switch to Standard'),
                  onPressed: !_paidActive ? null : () => _togglePlan(false, isHi),
                ),
                const SizedBox(height: 14),
                _PlanCard(
                  badge: isHi ? 'फ़्लीट मालिकों की पहली पसंद' : 'BEST FOR FLEETS',
                  title: isHi ? 'Margly फ़्लीट प्लान' : 'Margly Fleet Plan',
                  price: '₹199',
                  period: isHi ? '/ ट्रक / माह' : '/ truck / mo',
                  subtitle: isHi
                      ? 'एक ही रात के SOS पर ₹299 सीधी बचत!'
                      : 'Saves ₹299 on every single night/SOS breakdown.',
                  active: _paidActive,
                  highlight: true,
                  accent: MarglyColors.highwayOrange,
                  features: isHi
                      ? const [
                          '₹0 इमरजेंसी / रात SOS चार्ज (अनलिमिटेड)',
                          'प्रायोरिटी Wave-1 मैकेनिक डिस्पैच',
                          'फ़्लीट पोर्टल से रिमोट कोट अप्रूवल',
                          'कंसोलिडेटेड मासिक A4 GST बिलिंग',
                          'डेडिकेटेड हाइवे सपोर्ट व लाइव ट्रैकिंग',
                        ]
                      : const [
                          '₹0 emergency / night SOS surge (unlimited)',
                          'Priority Wave-1 mechanic dispatch',
                          'Remote quote approval via Fleet portal',
                          'Consolidated monthly A4 GST billing',
                          'Dedicated support & live tracking links',
                        ],
                  extraWidget: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isHi ? 'ट्रक संख्या चुनें' : 'Select truck count',
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '$_truckCount × ₹199 = ₹${_truckCount * 199}/mo',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _truckCount > 1
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _truckCount--);
                                }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.white),
                        ),
                        Text(
                          '$_truckCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        IconButton(
                          onPressed: _truckCount < 50
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _truckCount++);
                                }
                              : null,
                          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  ctaLabel: _paidActive
                      ? (isHi ? 'फ़्लीट प्लान सक्रिय है ✓' : 'Fleet Plan Active ✓')
                      : (isHi
                          ? 'प्लान लें — ₹${_truckCount * 199}/माह'
                          : 'Subscribe — ₹${_truckCount * 199}/mo'),
                  onPressed: _paidActive ? null : () => _togglePlan(true, isHi),
                ),
              ],

              const SizedBox(height: 16),
              Text(
                isHi
                    ? '* सभी कीमतों पर लागू GST अलग से। अभी यह डेमो अपग्रेड मोड में है — Razorpay लाइव जुड़ते ही रियल भुगतान शुरू हो जाएगा।'
                    : '* Applicable GST extra. Currently in demo mode — live Razorpay billing activates on production keys.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: MarglyColors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String? badge;
  final String title;
  final String price;
  final String period;
  final String subtitle;
  final bool active;
  final bool highlight;
  final Color accent;
  final List<String> features;
  final Widget? extraWidget;
  final String ctaLabel;
  final VoidCallback? onPressed;

  const _PlanCard({
    this.badge,
    required this.title,
    required this.price,
    required this.period,
    required this.subtitle,
    required this.active,
    required this.highlight,
    required this.accent,
    required this.features,
    this.extraWidget,
    required this.ctaLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlight ? MarglyColors.midnightSlate : Colors.white;
    final primaryText = highlight ? Colors.white : MarglyColors.textPrimary;
    final secondaryText =
        highlight ? const Color(0xFFCBD5E1) : MarglyColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: active
              ? MarglyColors.emerald
              : (highlight ? MarglyColors.midnightSlate : MarglyColors.border),
          width: active ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            title,
            style: TextStyle(
              color: primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                period,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: secondaryText, fontSize: 12.8),
          ),
          const SizedBox(height: 16),
          ...features.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: highlight ? MarglyColors.emerald : accent,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      f,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 13.2,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (extraWidget != null) extraWidget!,
          SosPrimaryButton(
            label: ctaLabel,
            icon: active ? Icons.verified_rounded : Icons.workspace_premium_rounded,
            color: active ? MarglyColors.emeraldDark : (highlight ? accent : MarglyColors.royalBlue),
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
