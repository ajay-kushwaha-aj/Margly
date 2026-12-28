import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_partner/screens/partner_shell.dart';

void main() {
  testWidgets('Partner Earnings opens job ledger detail and Cash Commission Due breakdown', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: MarglyTheme.light(isPartner: true),
          home: const PartnerShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Earnings tab
    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await tester.pumpAndSettle();

    // Tap Cash Commission Due card -> shows exact pending jobs (140 + 100 = 240)
    final dueCard = find.text('Cash Commission Due');
    await tester.scrollUntilVisible(dueCard, 250, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(dueCard);
    await tester.pumpAndSettle();
    await tester.tap(dueCard);
    await tester.pumpAndSettle();

    expect(find.text('कैश कमीशन बकाया विवरण'), findsOneWidget);
    expect(find.textContaining('MRG-77C09K'), findsWidgets);
    expect(find.textContaining('MRG-51D44N'), findsWidgets);
    expect(find.text('अभी UPI से ₹240 जमा करें'), findsOneWidget);

    // Close sheet and tap first ledger item -> opens full financial breakdown sheet
    await tester.tap(find.textContaining('MRG-77C09K').last);
    await tester.pumpAndSettle();
    expect(find.text('कुल बिल राशि (Gross)'), findsOneWidget);
    expect(find.text('आपकी नेट कमाई'), findsOneWidget);
    expect(find.text('₹1260'), findsWidgets);
    await tester.tap(find.text('ठीक है'));
    await tester.pumpAndSettle();

    // Open Cash Commission Due again and settle all dues
    await tester.tap(dueCard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('अभी UPI से ₹240 जमा करें'));
    await tester.pumpAndSettle();
    expect(find.text('सभी बकाया जमा हैं ✓'), findsOneWidget);
  });
}
