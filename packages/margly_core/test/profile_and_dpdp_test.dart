import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets('Material 3 Profile opens DPDP Act Consent Hub and displays data summary', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: Scaffold(
          body: MarglySettingsProfileScreen(
            userName: 'Ramesh Yadav',
            phone: '+919876543210',
            roleLabel: 'Driver',
            isVerified: true,
            isProOrFleet: false,
            language: AppLanguage.hi,
            onLanguageChanged: (_) {},
            onNameUpdated: (_) {},
            onLogout: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Masked phone displayed by default
    expect(find.text('+91****3210'), findsOneWidget);

    // Scroll to DPDP Consent Hub item and tap
    final dpdpTile = find.text('DPDP सहमति एवं डेटा अधिकार');
    await tester.scrollUntilVisible(dpdpTile, 250, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(dpdpTile);
    await tester.pumpAndSettle();
    await tester.tap(dpdpTile);
    await tester.pumpAndSettle();
    expect(find.text('DPDP Act डेटा व सहमति केंद्र'), findsOneWidget);

    // Open Data Summary modal (DPDP Sec. 11)
    final exportTile = find.text('मेरा डेटा सारांश देखें / डाउनलोड करें');
    await tester.scrollUntilVisible(exportTile, 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(exportTile);
    await tester.pumpAndSettle();
    await tester.tap(exportTile);
    await tester.pumpAndSettle();
    expect(find.text('आपका संग्रहीत डेटा सारांश'), findsOneWidget);
  });
}
