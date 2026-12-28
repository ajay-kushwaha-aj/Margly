import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_partner/screens/partner_shell.dart';

void main() {
  testWidgets('Partner Profile exposes Refer & Earn, Settings, Emergency Contacts, DPDP, and Privacy Policy', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: MarglyTheme.light(isPartner: true),
          home: const PartnerShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Profile tab in floating pill nav bar
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    // Tutorials card is first inside Profile
    expect(find.text('ट्यूटोरियल (Tutorials)'), findsOneWidget);

    // Verify dedicated Billing section header exists
    final billingLabel = find.text('बिलिंग');
    await tester.scrollUntilVisible(billingLabel, 250, scrollable: find.byType(Scrollable).first);
    expect(billingLabel, findsOneWidget);

    // Check Refer & Earn -> opens page with unique Margly... code
    final referTile = find.text('रेफ़र करें और कमाएँ');
    await tester.scrollUntilVisible(referTile, 250, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(referTile);
    await tester.pumpAndSettle();
    await tester.tap(referTile);
    await tester.pumpAndSettle();
    final expectedCode = MarglyReferralCode.forUser(
      userId: 'partner-demo-01',
      phone: '+917510066167',
    );
    expect(find.text(expectedCode), findsOneWidget);
    expect(expectedCode.startsWith('Margly'), isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Check Settings, DPDP, Privacy Policy & Emergency Contacts rows in clean section order
    for (final label in [
      'सेटिंग्स (Settings)',
      'DPDP सहमति एवं डेटा अधिकार',
      'गोपनीयता नीति',
    ]) {
      final f = find.text(label);
      await tester.scrollUntilVisible(f, 250, scrollable: find.byType(Scrollable).first);
      expect(f, findsOneWidget);
    }

    // Scroll back up to Emergency Contacts in Account & Safety section and open it
    final emergencyTile = find.text('आपातकालीन संपर्क');
    await tester.scrollUntilVisible(emergencyTile, -250, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(emergencyTile);
    await tester.pumpAndSettle();
    await tester.tap(emergencyTile);
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('मैन्युअली जोड़ें'), findsOneWidget);
    expect(find.text('संपर्क से चुनें'), findsOneWidget);
  });
}
