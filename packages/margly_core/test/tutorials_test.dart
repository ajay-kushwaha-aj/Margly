import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  testWidgets('Profile shows Tutorials card first and opens video tutorial detail sheet', (tester) async {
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

    // Tutorials card is visible right at the top of Profile
    final tutorialCard = find.text('ट्यूटोरियल (Tutorials)');
    expect(tutorialCard, findsOneWidget);
    final tutorialTop = tester.getTopLeft(tutorialCard).dy;
    final profileNameTop = tester.getTopLeft(find.text('Ramesh Yadav')).dy;
    expect(tutorialTop, lessThan(profileNameTop));

    // Tap to open Tutorials screen
    await tester.tap(tutorialCard);
    await tester.pumpAndSettle();
    expect(find.text('ट्यूटोरियल और वीडियो गाइड'), findsOneWidget);
    expect(find.text('हाइवे पर SOS मदद कैसे मँगाएँ?'), findsOneWidget);

    // Tap first tutorial to open video + steps detail sheet
    await tester.tap(find.text('हाइवे पर SOS मदद कैसे मँगाएँ?'));
    await tester.pumpAndSettle();
    expect(find.text('आसान स्टेप्स:'), findsOneWidget);
    expect(find.textContaining('वीडियो ट्यूटोरियल स्लॉट'), findsOneWidget);
  });
}
