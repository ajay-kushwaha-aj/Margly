import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_partner/main.dart';

void main() {
  testWidgets('Partner can trigger SOS alert modal and open active job flow', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MarglyPartnerApp()));
    await tester.pumpAndSettle();

    // Skip 4-slide onboarding -> Permissions -> Login -> Home
    await tester.tap(find.text('स्किप'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('अनुमति दें और आगे बढ़ें'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(0), 'Sharma Highway Truck Care');
    await tester.enterText(find.byType(EditableText).at(1), '7510066167');
    await tester.pump();
    final sendBtn = find.text('OTP भेजें');
    await tester.scrollUntilVisible(sendBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();
    final verifyBtn = find.text('OTP वेरिफ़ाई करें');
    await tester.scrollUntilVisible(verifyBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(verifyBtn);
    await tester.pumpAndSettle();

    // Scroll past Battery Optimization card & trigger demo incoming SOS siren modal
    final demoBtn = find.textContaining('SOS सायरन');
    await tester.scrollUntilVisible(demoBtn, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(demoBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('नया ट्रक ब्रेकडाउन SOS'), findsOneWidget);
    expect(find.text('45s'), findsOneWidget);

    // Accept job -> Active Job Stepper displays Start OTP prompt
    await tester.tap(find.text('जॉब ACCEPT करें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Start OTP वेरिफ़ाई करें'), findsOneWidget);
  });
}
