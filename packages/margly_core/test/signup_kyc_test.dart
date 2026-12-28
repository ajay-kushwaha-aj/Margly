import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets('Login page shows clean Sign Up card and completes full Driver Sign Up + KYC + Welcome Confetti flow', (tester) async {
    MarglySignUpResult? created;

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyAuthScreen(
          language: AppLanguage.hi,
          onToggleLanguage: () {},
          onAuthenticated: (_, _) {},
          onAccountCreated: (r) => created = r,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify clean Sign Up card exists and removed bottom strip does not
    final signUpCard = find.text('साइन अप');
    await tester.scrollUntilVisible(signUpCard, 250, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(signUpCard);
    await tester.pumpAndSettle();
    expect(find.text('Margly में नए हैं?'), findsOneWidget);
    expect(find.text('DPDP सुरक्षित'), findsNothing);
    expect(find.text('KYC नेटवर्क'), findsNothing);
    expect(find.text('GST इनवॉइस'), findsNothing);

    // Open Sign Up & KYC flow
    await tester.tap(signUpCard);
    await tester.pumpAndSettle();
    expect(find.text('नया अकाउंट और KYC'), findsOneWidget);

    // Step 1: Fill Personal Details + optional Emergency Contact
    final fields1 = find.byType(TextField);
    await tester.enterText(fields1.at(0), 'Amit Chauhan');
    await tester.enterText(fields1.at(1), '9876501122');
    expect(find.text('आपातकालीन संपर्क (वैकल्पिक)'), findsOneWidget);
    final pageScroll = find.byType(SingleChildScrollView).first;
    await tester.drag(pageScroll, const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.enterText(fields1.at(3), 'Sunita Chauhan');
    await tester.enterText(fields1.at(4), '9811122244');
    final next1 = find.text('OTP भेजें और आगे बढ़ें');
    await tester.dragUntilVisible(next1, pageScroll, const Offset(0, -250));
    await tester.ensureVisible(next1);
    await tester.pumpAndSettle();
    await tester.tap(next1);
    await tester.pumpAndSettle();

    // Step 2: Resend OTP MUST stay disabled while timer is active, then enable once expired!
    expect(find.text('मोबाइल नंबर सत्यापित करें'), findsOneWidget);
    await tester.tap(find.text('दोबारा भेजें'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('OTP भेजा गया ✓'), findsNothing);

    // Wait for 30s OTP expiry -> button enables and triggers resend feedback
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('OTP एक्सपायर हो गया'), findsOneWidget);
    await tester.tap(find.text('दोबारा भेजें'));
    await tester.pump();
    expect(find.text('OTP भेजा गया ✓'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final next2 = find.text('वेरिफ़ाई करें और KYC पर जाएँ');
    await tester.scrollUntilVisible(next2, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(next2);
    await tester.pumpAndSettle();

    // Step 3: Fill DL, Aadhaar (enter 14 digits -> formatter caps at 12 and formats 4-4-4), and tap all 4 upload tiles
    expect(find.text('KYC सत्यापन'), findsOneWidget);
    final fields3 = find.byType(TextField);
    await tester.enterText(fields3.at(0), 'HR5520220012345');
    await tester.enterText(fields3.at(1), '12345678901299');
    await tester.pump();
    final aadhaarField = tester.widget<TextField>(fields3.at(1));
    expect(aadhaarField.controller!.text, '1234  5678  9012');

    final doc1 = find.text('ड्राइविंग लाइसेंस फ़ोटो (Front)');
    await tester.scrollUntilVisible(doc1, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(doc1);
    await tester.tap(doc1);
    await tester.pump();
    final doc2 = find.text('लाइव सेल्फ़ी सत्यापन');
    await tester.scrollUntilVisible(doc2, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(doc2);
    await tester.tap(doc2);
    await tester.pump();
    final doc3 = find.text('आधार कार्ड फ़ोटो (Front)');
    await tester.scrollUntilVisible(doc3, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(doc3);
    await tester.tap(doc3);
    await tester.pump();
    final doc4 = find.text('आधार कार्ड फ़ोटो (Back)');
    await tester.scrollUntilVisible(doc4, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(doc4);
    await tester.tap(doc4);
    await tester.pump();

    final kycBtn = find.text('KYC पूरा करें और अकाउंट बनाएँ');
    ScaffoldMessenger.of(tester.element(find.byType(MarglySignUpKycScreen)))
        .clearSnackBars();
    await tester.pump();
    await tester.scrollUntilVisible(kycBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(kycBtn);
    await tester.pumpAndSettle();
    await tester.tap(kycBtn);
    await tester.pump(const Duration(milliseconds: 750));

    // Step 4: Welcome + Confetti + Masked Aadhaar + Unique Margly Referral Code
    expect(find.text('स्वागत है, Amit Chauhan!'), findsOneWidget);
    expect(find.text('वेरिफ़ाइड ✓'), findsOneWidget);
    expect(find.text('XXXX-XXXX-9012'), findsOneWidget);
    expect(find.textContaining('Margly'), findsWidgets);

    // Return to Login page
    final loginBtn = find.text('अब लॉगिन करें');
    await tester.scrollUntilVisible(loginBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    expect(created, isNotNull);
    expect(created!.name, 'Amit Chauhan');
    expect(created!.phone, '+919876501122');
    expect(created!.maskedAadhaar, 'XXXX-XXXX-9012');
    expect(created!.referralCode.startsWith('Margly'), isTrue);
    expect(created!.emergencyContact, isNotNull);
    expect(created!.emergencyContact!.name, 'Sunita Chauhan');
    expect(created!.emergencyContact!.phone, '+919811122244');
    expect(created!.openHomeDirectly, isFalse);
  });

  testWidgets('Partner Sign Up validates shop name and rejects invalid referral prefix', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(isPartner: true),
        home: MarglySignUpKycScreen(
          language: AppLanguage.en,
          onToggleLanguage: () {},
          isPartner: true,
          onComplete: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pageScroll = find.byType(SingleChildScrollView).first;
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Vikram Mechanic');
    await tester.enterText(fields.at(1), 'Vikram Truck Works');
    await tester.drag(pageScroll, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), 'Near Neemrana Flyover, KM 122');
    await tester.drag(pageScroll, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(3), '9811122233');
    await tester.enterText(fields.at(4), 'BADCODE99');

    final next = find.text('Send OTP & continue');
    await tester.dragUntilVisible(next, pageScroll, const Offset(0, -250));
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.textContaining('Referral code must start with "Margly"'), findsOneWidget);
  });
}
