import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets(
      'KYC lifecycle stays pending -> shows Admin re-upload request -> user re-uploads & resubmits -> Admin approves',
      (tester) async {
    final store = MarglyKycStore(isPartner: true);
    store.markPendingAfterSignUp(aadhaarLast4: '9876');
    expect(store.status, KycLifecycleStatus.pending);
    expect(store.aadhaarMasked, 'XXXX-XXXX-9876');

    await tester.pumpWidget(
      MaterialApp(
        home: MarglyKycStatusScreen(
          language: AppLanguage.hi,
          isPartner: true,
          store: store,
        ),
      ),
    );

    expect(find.text('KYC सत्यापन पेंडिंग'), findsOneWidget);

    // Admin dispatches re-upload request for Live Selfie + Aadhaar Back
    store.dispatchReuploadRequest(
      docTypes: const ['live_selfie', 'aadhaar_back'],
      note: 'Retake clear daytime selfie and Aadhaar back',
    );
    await tester.pumpAndSettle();

    expect(find.text('डॉक्यूमेंट री-अपलोड आवश्यक'), findsOneWidget);
    expect(find.textContaining('Retake clear daytime selfie'), findsWidgets);
    expect(store.pendingReuploads, 2);

    // Re-upload both flagged documents inside the app
    await tester.tap(find.text('दोबारा अपलोड करें').first);
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('दोबारा अपलोड करें'), 180);
    await tester.tap(find.text('दोबारा अपलोड करें').first);
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
    await tester.pumpAndSettle();
    expect(store.pendingReuploads, 0);

    // Resubmit for Admin review
    await tester.scrollUntilVisible(find.text('दोबारा जाँच के लिए भेजें'), 200);
    await tester.tap(find.text('दोबारा जाँच के लिए भेजें'));
    await tester.pumpAndSettle();
    expect(store.status, KycLifecycleStatus.resubmitted);

    // Admin approves
    store.markVerified();
    await tester.pumpAndSettle();
    expect(find.text('KYC वेरिफ़ाइड ✓'), findsOneWidget);
  });
}
