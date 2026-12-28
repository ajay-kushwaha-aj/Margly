import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../services/kyc_store.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Shared KYC Status & Re-upload Hub for Driver & Partner apps.
/// Keeps newly registered accounts `pending` until Admin approves, surfaces
/// exact per-document re-upload requests sent from `/admin/kyc`, and lets
/// users re-upload flagged documents and resubmit cleanly.
class MarglyKycStatusScreen extends StatefulWidget {
  final AppLanguage language;
  final bool isPartner;
  final MarglyKycStore? store;

  const MarglyKycStatusScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.store,
  });

  @override
  State<MarglyKycStatusScreen> createState() => _MarglyKycStatusScreenState();
}

class _MarglyKycStatusScreenState extends State<MarglyKycStatusScreen> {
  late final MarglyKycStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ??
        (widget.isPartner
            ? MarglyKycStore.partnerShared
            : MarglyKycStore.driverShared);
    _store.addListener(_onStoreChange);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChange);
    super.dispose();
  }

  void _onStoreChange() {
    if (mounted) setState(() {});
  }

  int _activeStepIndex(KycLifecycleStatus s) {
    switch (s) {
      case KycLifecycleStatus.pending:
        return 2;
      case KycLifecycleStatus.changesRequested:
        return 1;
      case KycLifecycleStatus.resubmitted:
        return 2;
      case KycLifecycleStatus.verified:
        return 4;
      case KycLifecycleStatus.rejected:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final status = _store.status;
    final docs = _store.documents;
    final remaining = _store.pendingReuploads;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;

    final (bannerBg, bannerBorder, bannerInk, bannerIcon, bannerTitle, bannerSub) =
        switch (status) {
      KycLifecycleStatus.verified => (
          MarglyColors.emeraldTint,
          MarglyColors.emerald.withValues(alpha: 0.4),
          MarglyColors.emeraldDark,
          Icons.verified_rounded,
          isHi ? 'KYC वेरिफ़ाइड ✓' : 'KYC Verified ✓',
          isHi
              ? 'आपका अकाउंट एडमिन टीम द्वारा सत्यापित हो चुका है।'
              : 'Your account has been verified by the Margly KYC team.',
        ),
      KycLifecycleStatus.changesRequested => (
          MarglyColors.warningTint,
          MarglyColors.warning.withValues(alpha: 0.45),
          const Color(0xFF92400E),
          Icons.upload_file_rounded,
          isHi ? 'डॉक्यूमेंट री-अपलोड आवश्यक' : 'Re-upload required',
          _store.officerNote ??
              (isHi
                  ? 'कृपया चिह्नित दस्तावेज़ दोबारा स्पष्ट फ़ोटो के साथ अपलोड करें।'
                  : 'Please re-upload the flagged document(s) clearly.'),
        ),
      KycLifecycleStatus.resubmitted => (
          const Color(0xFFEEF2FF),
          MarglyColors.royalBlue.withValues(alpha: 0.3),
          MarglyColors.royalBlue,
          Icons.schedule_send_rounded,
          isHi ? 'दोबारा जाँच के लिए भेजा गया' : 'Resubmitted for review',
          isHi
              ? 'नए दस्तावेज़ एडमिन को भेजे जा चुके हैं। सत्यापन होते ही यहाँ अपडेट मिलेगा।'
              : 'Your updated documents are back in the Admin KYC review queue.',
        ),
      KycLifecycleStatus.rejected => (
          const Color(0xFFFEE2E2),
          MarglyColors.danger.withValues(alpha: 0.4),
          MarglyColors.danger,
          Icons.cancel_outlined,
          isHi ? 'KYC अस्वीकृत' : 'KYC rejected',
          _store.officerNote ??
              (isHi
                  ? 'कृपया सहायता टीम से संपर्क करें।'
                  : 'Please contact Margly support for further details.'),
        ),
      KycLifecycleStatus.pending => (
          const Color(0xFFFFF7ED),
          MarglyColors.highwayOrange.withValues(alpha: 0.4),
          const Color(0xFF9A3412),
          Icons.hourglass_top_rounded,
          isHi ? 'KYC सत्यापन पेंडिंग' : 'KYC pending verification',
          isHi
              ? 'साइन-अप पूरा हो चुका है। एडमिन / KYC ऑफिसर के अप्रूवल तक स्थिति पेंडिंग रहेगी।'
              : 'Sign-up is complete. Your KYC stays pending until reviewed by a Margly KYC Officer.',
        ),
    };

    final stepIndex = _activeStepIndex(status);
    final steps = isHi
        ? const ['साइन-अप पूर्ण', 'दस्तावेज़ अपलोड', 'एडमिन जाँच', 'वेरिफ़ाइड']
        : const ['Signed up', 'Docs uploaded', 'Admin review', 'Verified'];

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: accent,
        title: Text(
          isHi ? 'KYC वेरिफ़िकेशन स्थिति' : 'KYC verification',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
            children: [
              // 1. Live Status Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bannerBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: bannerBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(bannerIcon, color: bannerInk, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bannerTitle,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: bannerInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            bannerSub,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: bannerInk.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. 4-Step Sequence Progress Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isHi ? 'वेरिफ़िकेशन प्रक्रिया' : 'Verification sequence',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: MarglyColors.textPrimary,
                          ),
                        ),
                        Text(
                          _store.aadhaarMasked,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: MarglyColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: List.generate(steps.length, (i) {
                        final done = i < stepIndex;
                        final current = i == stepIndex &&
                            status != KycLifecycleStatus.verified;
                        return Expanded(
                          child: Column(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done
                                      ? MarglyColors.emerald
                                      : current
                                          ? MarglyColors.highwayOrange
                                          : const Color(0xFFE2E8F0),
                                ),
                                child: Icon(
                                  done
                                      ? Icons.check_rounded
                                      : current
                                          ? Icons.more_horiz_rounded
                                          : Icons.circle,
                                  size: done || current ? 16 : 6,
                                  color: done || current
                                      ? Colors.white
                                      : MarglyColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                steps[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: done || current
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: done || current
                                      ? MarglyColors.textPrimary
                                      : MarglyColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 3. Per-Document Status & Re-upload Controls
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHi
                      ? 'अपलोड किए गए दस्तावेज़ (${docs.length})'
                      : 'Submitted documents (${docs.length})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: MarglyColors.textSecondary,
                  ),
                ),
              ),
              ...docs.map((doc) {
                final needsReupload =
                    doc.state == KycDocReviewState.reuploadRequired;
                final isDocVerified = doc.state == KycDocReviewState.verified;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: needsReupload
                          ? const Color(0xFFFFFBEB)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: needsReupload
                            ? MarglyColors.warning.withValues(alpha: 0.6)
                            : isDocVerified
                                ? MarglyColors.emerald.withValues(alpha: 0.4)
                                : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isDocVerified
                                  ? Icons.check_circle_rounded
                                  : needsReupload
                                      ? Icons.error_outline_rounded
                                      : Icons.description_outlined,
                              size: 20,
                              color: isDocVerified
                                  ? MarglyColors.emeraldDark
                                  : needsReupload
                                      ? MarglyColors.warning
                                      : MarglyColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isHi ? doc.titleHi : doc.titleEn,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: MarglyColors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDocVerified
                                    ? MarglyColors.emeraldTint
                                    : needsReupload
                                        ? const Color(0xFFFEE2E2)
                                        : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isDocVerified
                                    ? (isHi ? 'क्लियर' : 'Verified')
                                    : needsReupload
                                        ? (isHi ? 'री-अपलोड' : 'Re-upload')
                                        : (isHi ? 'पेंडिंग' : 'Pending'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDocVerified
                                      ? MarglyColors.emeraldDark
                                      : needsReupload
                                          ? MarglyColors.danger
                                          : MarglyColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (doc.issueNote != null &&
                            doc.issueNote!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            isHi
                                ? 'एडमिन संदेश: ${doc.issueNote}'
                                : 'Officer note: ${doc.issueNote}',
                            style: const TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                        if (needsReupload) ...[
                          const SizedBox(height: 10),
                          MarglyPressScale(
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  _store.reuploadDocument(doc.docType);
                                  ScaffoldMessenger.of(context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 2),
                                      content: Text(
                                        isHi
                                            ? '${doc.titleHi} दोबारा अपलोड हो गया ✓'
                                            : '${doc.titleEn} re-uploaded ✓',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.camera_alt_outlined,
                                    size: 16),
                                label: Text(
                                  isHi
                                      ? 'दोबारा अपलोड करें'
                                      : 'Re-upload document',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF92400E),
                                  side: const BorderSide(
                                      color: MarglyColors.warning),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),

              // 4. Resubmit Action when Officer requested changes
              if (status == KycLifecycleStatus.changesRequested) ...[
                const SizedBox(height: 10),
                MarglyPressScale(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: MarglyColors.royalBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: remaining > 0
                          ? null
                          : () {
                              final ok = _store.submitForReview();
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isHi
                                          ? 'KYC दोबारा एडमिन जाँच के लिए भेज दिया गया है।'
                                          : 'KYC resubmitted to Admin review queue.',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: Text(
                        remaining > 0
                            ? (isHi
                                ? 'पहले $remaining दस्तावेज़ री-अपलोड करें'
                                : 'Re-upload $remaining document(s) first')
                            : (isHi
                                ? 'दोबारा जाँच के लिए भेजें'
                                : 'Resubmit for verification'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
