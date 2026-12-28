import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_driver/main.dart';

void main() {
  testWidgets('Driver can complete login and trigger SOS searching screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MarglyDriverApp()));
    await tester.pumpAndSettle();

    // Skip 4-slide onboarding -> Permissions -> Login -> Home
    await tester.tap(find.text('स्किप'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('अनुमति दें और आगे बढ़ें'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, '9876543210');
    await tester.pump();
    final sendBtn = find.text('OTP भेजें');
    await tester.scrollUntilVisible(sendBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();
    final verifyBtn = find.text('OTP वेरिफ़ाई करें');
    await tester.scrollUntilVisible(verifyBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(verifyBtn);
    await tester.pumpAndSettle();

    // Verify SOS Home renders and scroll down the ListView to the SOS button
    expect(find.text('क्या समस्या हुई है?'), findsOneWidget);
    final sosBtn = find.text('नज़दीकी मैकेनिक खोजें');
    await tester.scrollUntilVisible(sosBtn, 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(sosBtn);
    await tester.pumpAndSettle();
    await tester.tap(sosBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('नज़दीकी मैकेनिक को अलर्ट जा रहा है'), findsOneWidget);

    // Wait for Wave 1 simulated accept (3s timer) so no pending timer leaks after test
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('मैकेनिक मिल गया!'), findsOneWidget);
  });
}
