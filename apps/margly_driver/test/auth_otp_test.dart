import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets('6-box OTP turns green when complete, merges with checkmark, and authenticates', (tester) async {
    String? authedPhone;
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyAuthScreen(
          language: AppLanguage.hi,
          defaultPhone: '9876543210',
          onToggleLanguage: () {},
          onAuthenticated: (phone, _) => authedPhone = phone,
          otpValiditySeconds: 30,
        ),
      ),
    );

    // Step 1 -> Scroll to Send OTP button and tap
    final sendBtn = find.text('OTP भेजें');
    await tester.scrollUntilVisible(sendBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();

    // All 6 distinct OTP boxes exist and auto-detected demo OTP fills them green
    for (var i = 0; i < 6; i++) {
      expect(find.byKey(ValueKey('otp_box_$i')), findsOneWidget);
    }
    expect(find.textContaining('0:30'), findsOneWidget);
    expect(find.textContaining('ऑटो-डिटेक्ट OTP भरा गया'), findsOneWidget);

    // Tap Verify -> triggers merge-to-checkmark animation and shows verified text
    final verifyBtn = find.text('OTP वेरिफ़ाई करें');
    await tester.scrollUntilVisible(verifyBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(verifyBtn);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('OTP सत्यापन सफल!'), findsOneWidget);

    // Let merge-to-checkmark complete -> invokes onAuthenticated
    await tester.pumpAndSettle();
    expect(authedPhone, '+919876543210');
  });

  testWidgets('Wrong OTP shows error banner and blocks authentication', (tester) async {
    var authed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyAuthScreen(
          language: AppLanguage.en,
          defaultPhone: '9876543210',
          onToggleLanguage: () {},
          onAuthenticated: (_, _) => authed = true,
          otpValiditySeconds: 30,
        ),
      ),
    );

    final sendBtn = find.text('Send OTP');
    await tester.scrollUntilVisible(sendBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();

    // Replace first box digit to make OTP invalid (923456)
    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '9');
    await tester.pump();

    final verifyBtn = find.text('Verify OTP');
    await tester.scrollUntilVisible(verifyBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(verifyBtn);
    await tester.pump();
    expect(find.text('Invalid OTP. Please try again.'), findsOneWidget);
    expect(authed, isFalse);
  });

  testWidgets('Expired OTP shows expired message and Resend resets timer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyAuthScreen(
          language: AppLanguage.en,
          defaultPhone: '9876543210',
          onToggleLanguage: () {},
          onAuthenticated: (_, _) {},
          otpValiditySeconds: 3,
        ),
      ),
    );

    final sendBtn = find.text('Send OTP');
    await tester.scrollUntilVisible(sendBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();
    expect(find.text('OTP expires in 0:03'), findsOneWidget);

    // Advance past expiry
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('OTP expired'), findsOneWidget);

    // Tap Resend OTP -> timer resets back to 0:03
    await tester.tap(find.text('Resend OTP').first);
    await tester.pump();
    expect(find.text('OTP expires in 0:03'), findsOneWidget);
  });
}
